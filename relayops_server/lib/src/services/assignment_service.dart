import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'assignment_rules.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'scheduler.dart';
import 'task_service.dart';

class AssignmentService {
  static const acceptWithin = Duration(minutes: 3);

  /// Gives a triaged incident to the best available responder, or flags it for
  /// an admin. For any other incident this changes nothing.
  static Future<Incident> assign(Session session, int incidentId) async {
    final found = (await Incident.db.findById(session, incidentId))!;
    Task? created;
    final result = await EventBus.transaction(session, (
      transaction,
      events,
    ) async {
      created = null;
      final incident = await lockIncident(
        session,
        found.workspaceId,
        incidentId,
        transaction,
      );
      if (incident.status != IncidentStatus.triaged ||
          incident.duplicateOfId != null ||
          incident.needsManualAssignment) {
        return incident;
      }

      final tasks = await Task.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(incident.workspaceId) &
            t.incidentId.equals(incidentId),
        transaction: transaction,
      );
      final failed = [
        for (final task in tasks)
          if (task.status == TaskStatus.declined ||
              task.status == TaskStatus.timedOut)
            task.assigneeMemberId,
      ];
      if (failed.length >= maxAttempts) {
        return _giveUp(session, incident, transaction, events);
      }

      // Locked in id order, so that simultaneous assignments queue up and each
      // one counts the tasks the previous one created.
      final responders = await WorkspaceMember.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(incident.workspaceId) &
            t.role.equals(MemberRole.responder) &
            t.availability.equals(Availability.available),
        orderBy: (t) => t.id,
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
      final (counted, idleSince) = await workload(session, [
        for (final member in responders)
          if (!failed.contains(member.id)) member,
      ], transaction: transaction);
      final best = eligible(
        rankResponders(incident, counted, idleSince: idleSince),
      ).firstOrNull;
      if (best == null) {
        return _giveUp(session, incident, transaction, events);
      }

      final task = await createTask(
        session,
        incident,
        best,
        attempt: tasks.length + 1,
        transaction: transaction,
      );
      created = task;
      return IncidentStateMachine.transition(
        session,
        incident.copyWith(assignedMemberId: best.member.id),
        IncidentStatus.assigned,
        eventType: 'assigned',
        message:
            'Assigned to ${best.member.displayName}: '
            '${assignmentReason(best, incident)}',
        publishAs: 'task_assigned',
        taskId: task.id,
        transaction: transaction,
        events: events,
      );
    });
    if (created case final task?) await scheduleTimeout(session, task);
    return result;
  }

  /// Each responder with their open tasks counted afresh, and when they last
  /// got work. Two queries however many responders there are.
  static Future<(List<WorkspaceMember>, Map<int, DateTime>)> workload(
    Session session,
    List<WorkspaceMember> members, {
    Transaction? transaction,
  }) async {
    if (members.isEmpty) return (members, <int, DateTime>{});
    final ids = {for (final member in members) member.id!};
    final workspaceId = members.first.workspaceId;
    final open = await Task.db.find(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) &
          t.assigneeMemberId.inSet(ids) &
          t.status.inSet(openTaskStatuses),
      transaction: transaction,
    );
    final recent = await Task.db.find(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) & t.assigneeMemberId.inSet(ids),
      orderBy: (t) => t.id.desc(),
      limit: 500,
      transaction: transaction,
    );
    final counts = <int, int>{};
    for (final task in open) {
      counts.update(task.assigneeMemberId, (n) => n + 1, ifAbsent: () => 1);
    }
    final idleSince = <int, DateTime>{};
    for (final task in recent) {
      idleSince.putIfAbsent(task.assigneeMemberId, () => task.assignedAt);
    }
    return (
      [
        for (final member in members)
          member.copyWith(activeTaskCount: counts[member.id] ?? 0),
      ],
      idleSince,
    );
  }

  static Future<Task> createTask(
    Session session,
    Incident incident,
    Fit fit, {
    required int attempt,
    required Transaction transaction,
    int? assignedByMemberId,
  }) async {
    final task = await Task.db.insertRow(
      session,
      Task(
        workspaceId: incident.workspaceId,
        incidentId: incident.id!,
        assigneeMemberId: fit.member.id!,
        assignedByMemberId: assignedByMemberId,
        assignmentScore: fit.score,
        acceptDeadline: DateTime.now().add(acceptWithin),
        proofPhotoUrls: [],
        attempt: attempt,
      ),
      transaction: transaction,
    );
    await refreshTaskCount(session, fit.member.id!, transaction);
    return task;
  }

  /// Should scheduling fail, the sweeper times overdue tasks out too.
  static Future<void> scheduleTimeout(Session session, Task task) async {
    try {
      await Scheduler.timeOutAt(session, task.id!, task.acceptDeadline);
    } catch (error, stackTrace) {
      session.log(
        'Escalation was not scheduled for task ${task.id}',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Future<Incident> _giveUp(
    Session session,
    Incident incident,
    Transaction transaction,
    Events events,
  ) async {
    final updated = await Incident.db.updateRow(
      session,
      incident.copyWith(
        needsManualAssignment: true,
        updatedAt: DateTime.now(),
      ),
      transaction: transaction,
    );
    await IncidentStateMachine.record(
      session,
      updated,
      eventType: 'escalated',
      message: 'No responder available. Needs manual assignment.',
      transaction: transaction,
    );
    events.add(EventBus.about('needs_manual_assignment', updated));
    return updated;
  }
}
