import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'server_cache.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'notifier.dart';
import 'targets.dart';

const openTaskStatuses = {
  TaskStatus.pending,
  TaskStatus.accepted,
  TaskStatus.inProgress,
};

/// Locks the member and recounts their open tasks, so the stored counter can
/// never drift.
Future<WorkspaceMember?> refreshTaskCount(
  Session session,
  int memberId,
  Transaction transaction,
) async {
  final member = await WorkspaceMember.db.findById(
    session,
    memberId,
    lockMode: LockMode.forUpdate,
    transaction: transaction,
  );
  if (member == null) return null;
  final count = await Task.db.count(
    session,
    where: (t) =>
        t.workspaceId.equals(member.workspaceId) &
        t.assigneeMemberId.equals(memberId) &
        t.status.inSet(openTaskStatuses),
    transaction: transaction,
  );
  final updated = await WorkspaceMember.db.updateRow(
    session,
    member.copyWith(activeTaskCount: count),
    transaction: transaction,
  );
  await ServerCache.forgetMember(session, updated);
  return updated;
}

/// Ends every open task of an incident with the status [as].
Future<void> closeOpenTasks(
  Session session,
  Incident incident,
  Transaction transaction, {
  TaskStatus as = TaskStatus.reassigned,
}) async {
  final open = await Task.db.find(
    session,
    where: (t) =>
        t.workspaceId.equals(incident.workspaceId) &
        t.incidentId.equals(incident.id!) &
        t.status.inSet(openTaskStatuses),
    transaction: transaction,
  );
  for (final task in open) {
    await Task.db.updateRow(
      session,
      task.copyWith(status: as),
      transaction: transaction,
    );
    await refreshTaskCount(session, task.assigneeMemberId, transaction);
  }
}

/// Ends the open task and puts its incident back to triaged. After
/// [maxAttempts] refusals or timeouts the priority goes up a level and an
/// admin has to step in.
Future<void> returnToQueue(
  Session session,
  Incident incident,
  Task task, {
  required TaskStatus as,
  required String eventType,
  required String message,
  required String publishAs,
  required Transaction transaction,
  required Events events,
  int? actorMemberId,
}) async {
  await closeOpenTasks(session, incident, transaction, as: as);
  final queued = await IncidentStateMachine.transition(
    session,
    incident.copyWith(assignedMemberId: null),
    IncidentStatus.triaged,
    eventType: eventType,
    message: message,
    publishAs: publishAs,
    memberId: task.assigneeMemberId,
    taskId: task.id,
    actorMemberId: actorMemberId,
    transaction: transaction,
    events: events,
  );
  final failures = await Task.db.count(
    session,
    where: (t) =>
        t.workspaceId.equals(queued.workspaceId) &
        t.incidentId.equals(queued.id!) &
        t.status.inSet({TaskStatus.declined, TaskStatus.timedOut}),
    transaction: transaction,
  );
  if (failures < maxAttempts || queued.needsManualAssignment) return;

  final top = Priority.values.length - 1;
  final raised = Priority.values[(queued.priority.index + 1).clamp(0, top)];
  final flagged = await Incident.db.updateRow(
    session,
    Targets.apply(queued, raised).copyWith(
      needsManualAssignment: true,
      updatedAt: DateTime.now(),
    ),
    transaction: transaction,
  );
  await IncidentStateMachine.record(
    session,
    flagged,
    eventType: 'escalated',
    message: 'Escalated after $failures attempts. Needs manual assignment.',
    transaction: transaction,
  );
  events.add(EventBus.about('needs_manual_assignment', flagged));
  await Notifier.tell(
    session,
    flagged,
    NoticeType.needsAssignment,
    admins: true,
    transaction: transaction,
    events: events,
  );
}

/// Refusals and timeouts after which the system stops trying.
const maxAttempts = 3;
