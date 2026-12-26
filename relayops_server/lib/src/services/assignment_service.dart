import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'assignment_rules.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'notifier.dart';
import 'scheduler.dart';
import 'server_cache.dart';
import 'task_service.dart';

class AssignmentService {
  static const acceptWithin = Duration(minutes: 3);

  /// Gives a triaged incident to the best available responder, or flags it for
  /// an admin. For any other incident this changes nothing.
  /// Pass [workspaceId] when it is known, to save a read.
  static Future<Incident> assign(
    Session session,
    int incidentId, {
    int? workspaceId,
  }) async {
    final workspace =
        workspaceId ??
        (await Incident.db.findById(session, incidentId))!.workspaceId;
    Task? created;
    final result = await EventBus.transaction(session, (
      transaction,
      events,
    ) async {
      created = null;
      final incident = await lockIncident(
        session,
        workspace,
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

      // Who may take it depends on skills only, so it is decided from a plain
      // read. Only those people are then locked.
      final available = await WorkspaceMember.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(incident.workspaceId) &
            t.role.equals(MemberRole.responder) &
            t.availability.equals(Availability.available),
        transaction: transaction,
      );
      final candidateIds = {
        for (final fit in eligible(
          rankResponders(incident, [
            for (final member in available)
              if (!failed.contains(member.id)) member,
          ]),
        ))
          fit.member.id!,
      };
      final locked = await lockCandidates(session, candidateIds, transaction);
      final (counted, idleSince) = await workload(
        session,
        locked,
        transaction: transaction,
      );
      final best = rankResponders(
        incident,
        counted,
        idleSince: idleSince,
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
        countedUnderLock: true,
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

  /// Locks the candidates that no other assignment holds right now, so
  /// simultaneous reports go to different people in parallel. A held row's
  /// count may be about to change, so it is skipped rather than read. Only
  /// when every candidate is held does this wait for them, in id order.
  /// Either way, each locked person's open tasks are counted after the lock,
  /// so the count includes every task already committed for them.
  static Future<List<WorkspaceMember>> lockCandidates(
    Session session,
    Set<int> ids,
    Transaction transaction,
  ) async {
    if (ids.isEmpty) return const [];
    Future<List<WorkspaceMember>> lock(LockBehavior behavior) =>
        WorkspaceMember.db.find(
          session,
          // Checked again under the lock: availability may have changed.
          where: (t) =>
              t.id.inSet(ids) &
              t.role.equals(MemberRole.responder) &
              t.availability.equals(Availability.available),
          orderBy: (t) => t.id,
          lockMode: LockMode.forUpdate,
          lockBehavior: behavior,
          transaction: transaction,
        );
    final free = await lock(LockBehavior.skipLocked);
    return free.isNotEmpty ? free : lock(LockBehavior.wait);
  }

  /// Each responder with their open tasks counted afresh, and when they last
  /// got work. One grouped query however many responders there are.
  static Future<(List<WorkspaceMember>, Map<int, DateTime>)> workload(
    Session session,
    List<WorkspaceMember> members, {
    Transaction? transaction,
  }) async {
    if (members.isEmpty) return (members, <int, DateTime>{});
    final rows = await session.db.unsafeQuery(
      '''
      SELECT "assigneeMemberId" AS member,
             count(*) FILTER (WHERE status = ANY(@open)) AS open,
             max("assignedAt") AS last
      FROM task
      WHERE "workspaceId" = @workspace AND "assigneeMemberId" = ANY(@ids)
      GROUP BY "assigneeMemberId"
      ''',
      parameters: QueryParameters.named({
        'workspace': members.first.workspaceId,
        'ids': [for (final member in members) member.id!],
        'open': [for (final status in openTaskStatuses) status.name],
      }),
      transaction: transaction,
    );
    final counts = <int, int>{};
    final idleSince = <int, DateTime>{};
    for (final row in rows) {
      final map = row.toColumnMap();
      final id = map['member'] as int;
      counts[id] = map['open'] as int;
      idleSince[id] = map['last'] as DateTime;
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
    bool countedUnderLock = false,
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
    if (countedUnderLock) {
      // The member row is locked and its open tasks were just counted, so
      // the new count is known without counting again.
      final updated = await WorkspaceMember.db.updateRow(
        session,
        fit.member.copyWith(activeTaskCount: fit.member.activeTaskCount + 1),
        transaction: transaction,
      );
      await ServerCache.forgetMember(session, updated);
    } else {
      await refreshTaskCount(session, fit.member.id!, transaction);
    }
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
    await Notifier.tell(
      session,
      updated,
      NoticeType.needsAssignment,
      admins: true,
      transaction: transaction,
      events: events,
    );
    return updated;
  }
}
