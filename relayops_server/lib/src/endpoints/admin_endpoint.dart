import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/assignment_rules.dart';
import '../services/assignment_service.dart';
import '../services/event_bus.dart';
import '../services/incident_state_machine.dart';
import '../services/task_service.dart';
import '../seed/demo_seed.dart';
import '../services/workspace_guard.dart';
import '../util/rate_limiter.dart';
import '../util/validators.dart';
import 'member_endpoint.dart';

/// The dashboard and the decisions only an admin makes.
class AdminEndpoint extends Endpoint {
  static const _averageOver = 200;

  static final _resetLimiter = AttemptLimiter(
    limit: 2,
    window: const Duration(minutes: 1),
  );

  @override
  bool get requireLogin => true;

  Future<DashboardSummary> dashboardSummary(
    Session session,
    int workspaceId,
  ) async {
    await _requireAdmin(session, workspaceId);
    const openStatuses = {
      IncidentStatus.reported,
      IncidentStatus.triaged,
      IncidentStatus.assigned,
      IncidentStatus.accepted,
      IncidentStatus.inProgress,
    };
    Future<int> count(Expression Function(IncidentTable t) where) =>
        Incident.db.count(
          session,
          where: (t) => t.workspaceId.equals(workspaceId) & where(t),
        );

    final (open, critical, unassigned, toVerify) = await (
      count(
        (t) => t.status.inSet(openStatuses) & t.duplicateOfId.equals(null),
      ),
      count(
        (t) =>
            t.status.inSet(openStatuses) &
            t.duplicateOfId.equals(null) &
            t.priority.equals(Priority.critical),
      ),
      count(
        (t) =>
            t.status.equals(IncidentStatus.triaged) &
            t.needsManualAssignment.equals(true),
      ),
      count((t) => t.status.equals(IncidentStatus.resolved)),
    ).wait;

    // The averages are worked out by the database over the newest reports, so
    // no rows travel to the server however large the workspace is.
    final averages = await session.db.unsafeQuery(
      '''
      WITH recent AS (
        SELECT id, "createdAt", "resolvedAt" FROM incident
        WHERE "workspaceId" = @workspace
        ORDER BY id DESC LIMIT @limit
      )
      SELECT
        (SELECT avg(extract(epoch FROM (first_task.at - recent."createdAt")))::float8
           FROM recent JOIN (
             SELECT "incidentId", min("assignedAt") AS at FROM task
             WHERE "workspaceId" = @workspace AND "incidentId" IN (SELECT id FROM recent)
             GROUP BY "incidentId"
           ) first_task ON first_task."incidentId" = recent.id) AS assign_seconds,
        (SELECT avg(extract(epoch FROM ("resolvedAt" - "createdAt")))::float8
           FROM recent WHERE "resolvedAt" IS NOT NULL) AS resolve_seconds
      ''',
      parameters: QueryParameters.named({
        'workspace': workspaceId,
        'limit': _averageOver,
      }),
    );
    int? seconds(Object? value) =>
        value == null ? null : (value as num).round();
    final row = averages.first.toColumnMap();

    return DashboardSummary(
      open: open,
      critical: critical,
      needsAssignment: unassigned,
      toVerify: toVerify,
      averageAssignSeconds: seconds(row['assign_seconds']),
      averageResolveSeconds: seconds(row['resolve_seconds']),
    );
  }

  /// Whether this is the shared demo workspace, which an admin may reset.
  Future<bool> isDemoWorkspace(Session session, int workspaceId) async {
    await _requireAdmin(session, workspaceId);
    return DemoSeed.isDemo(session, workspaceId);
  }

  /// Puts the demo workspace back to its starting state, for the next visitor.
  /// Refused for every other workspace.
  Future<void> resetDemo(Session session, int workspaceId) async {
    await _requireAdmin(session, workspaceId);
    if (!await DemoSeed.isDemo(session, workspaceId)) {
      throw RelayException(
        code: RelayErrorCode.forbidden,
        message: 'Only the demo workspace can be reset.',
      );
    }
    _resetLimiter.acquire('${session.authenticated?.userIdentifier}');
    await DemoSeed.reset(session, workspaceId);
    await EventBus.publish(
      session,
      WorkspaceEvent(eventType: 'demo_reset', workspaceId: workspaceId),
    );
  }

  Future<WorkspaceMetadata> workspaceMetadata(
    Session session,
    int workspaceId,
  ) async {
    await _requireAdmin(session, workspaceId);
    final (categories, zones, skills) = await (
      Category.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) & t.isActive.equals(true),
        orderBy: (t) => t.id,
      ),
      Zone.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) & t.isActive.equals(true),
        orderBy: (t) => t.name,
      ),
      SkillDef.db.find(
        session,
        where: (t) => t.workspaceId.equals(workspaceId),
        orderBy: (t) => t.id,
      ),
    ).wait;
    return WorkspaceMetadata(
      categories: [
        for (final c in categories) Option(key: c.key, label: c.label),
      ],
      zones: [for (final z in zones) z.name],
      skills: [for (final s in skills) Option(key: s.key, label: s.label)],
    );
  }

  /// Every responder ranked for this incident, available or not.
  Future<List<Candidate>> listCandidates(
    Session session,
    int workspaceId,
    int incidentId,
  ) async {
    await _requireAdmin(session, workspaceId);
    final incident = await _find(session, workspaceId, incidentId);
    final responders = await WorkspaceMember.db.find(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) &
          t.role.equals(MemberRole.responder),
      limit: 100,
    );
    final (counted, idleSince) = await AssignmentService.workload(
      session,
      responders,
    );
    return [
      for (final fit in rankResponders(
        incident,
        counted,
        idleSince: idleSince,
      ))
        Candidate(
          member: MemberEndpoint.info(fit.member),
          score: fit.score,
          skillMatch: fit.skillMatch,
          reason: assignmentReason(fit, incident),
        ),
    ];
  }

  /// Any responder, whatever their skills or availability. Replaces the
  /// current task.
  Future<void> assignManually(
    Session session,
    int workspaceId,
    int incidentId,
    int memberId,
  ) async {
    final admin = await _requireAdmin(session, workspaceId);
    final task = await EventBus.transaction(session, (
      transaction,
      events,
    ) async {
      var incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      if (incident.duplicateOfId != null) {
        throw _conflict('Unmerge this report before assigning it.');
      }
      final target = await WorkspaceMember.db.findFirstRow(
        session,
        where: (t) =>
            t.id.equals(memberId) &
            t.workspaceId.equals(workspaceId) &
            t.role.equals(MemberRole.responder),
        transaction: transaction,
      );
      if (target == null) throw WorkspaceGuard.notFound('Responder');
      final tasks = await Task.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) & t.incidentId.equals(incidentId),
        transaction: transaction,
      );

      final current = tasks
          .where((t) => openTaskStatuses.contains(t.status))
          .firstOrNull;
      if (current != null) {
        if (current.assigneeMemberId == memberId) {
          throw _conflict('${target.displayName} already has this task.');
        }
        await closeOpenTasks(session, incident, transaction);
        incident = await IncidentStateMachine.transition(
          session,
          incident.copyWith(assignedMemberId: null),
          IncidentStatus.triaged,
          eventType: 'reassigned',
          message: 'Taken back for reassignment',
          publishAs: 'status_changed',
          actorMemberId: admin.id,
          memberId: current.assigneeMemberId,
          transaction: transaction,
          events: events,
        );
      }

      final (counted, _) = await AssignmentService.workload(session, [
        target,
      ], transaction: transaction);
      final fit = rankResponders(incident, counted).single;
      final created = await AssignmentService.createTask(
        session,
        incident,
        fit,
        attempt: tasks.length + 1,
        assignedByMemberId: admin.id,
        transaction: transaction,
      );
      await IncidentStateMachine.transition(
        session,
        incident.copyWith(
          assignedMemberId: memberId,
          needsManualAssignment: false,
        ),
        IncidentStatus.assigned,
        eventType: 'assigned',
        message:
            'Assigned to ${target.displayName} by an admin: '
            '${assignmentReason(fit, incident)}',
        publishAs: 'task_assigned',
        actorMemberId: admin.id,
        taskId: created.id,
        transaction: transaction,
        events: events,
      );
      return created;
    });
    await AssignmentService.scheduleTimeout(session, task);
  }

  Future<void> verifyResolution(
    Session session,
    int workspaceId,
    int incidentId,
  ) async {
    final admin = await _requireAdmin(session, workspaceId);
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      await IncidentStateMachine.transition(
        session,
        incident.copyWith(verifiedAt: DateTime.now()),
        IncidentStatus.verified,
        eventType: 'verified',
        message: 'Resolution verified',
        actorMemberId: admin.id,
        transaction: transaction,
        events: events,
      );
    });
  }

  /// Puts a verified or cancelled incident back in the queue and assigns it
  /// again, as if the work was not done.
  Future<void> reopenIncident(
    Session session,
    int workspaceId,
    int incidentId,
    String reason,
  ) async {
    final admin = await _requireAdmin(session, workspaceId);
    final clean = requireText(
      reason,
      field: 'The reason',
      minLength: 3,
      maxLength: 500,
    );
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      await closeOpenTasks(session, incident, transaction);
      await IncidentStateMachine.transition(
        session,
        incident.copyWith(
          assignedMemberId: null,
          duplicateOfId: null,
          needsManualAssignment: false,
          resolvedAt: null,
          verifiedAt: null,
        ),
        IncidentStatus.triaged,
        eventType: 'reopened',
        message: 'Reopened: $clean',
        publishAs: 'status_changed',
        actorMemberId: admin.id,
        transaction: transaction,
        events: events,
      );
    });
    await AssignmentService.assign(session, incidentId);
  }

  /// The last [days] days of activity, for the analytics screen.
  Future<AnalyticsSummary> analytics(
    Session session,
    int workspaceId,
    int days,
  ) async {
    await _requireAdmin(session, workspaceId);
    final span = days.clamp(1, 30);
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final since = today.subtract(Duration(days: span - 1));

    // Reported in the window, or resolved in it. Capped so a busy workspace
    // cannot make this slow.
    final incidents = await Incident.db.find(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) &
          ((t.createdAt >= since) | (t.resolvedAt >= since)),
      orderBy: (t) => t.id.desc(),
      limit: 2000,
    );
    DateTime dayOf(DateTime time) {
      final utc = time.toUtc();
      return DateTime.utc(utc.year, utc.month, utc.day);
    }

    final reported = <DateTime, int>{};
    final resolved = <DateTime, int>{};
    final categories = <String, int>{};
    final resolveTimes = <Duration>[];
    final resolvedIds = <int>{};
    var reportedTotal = 0;
    var resolvedTotal = 0;
    for (final incident in incidents) {
      if (!incident.createdAt.toUtc().isBefore(since)) {
        reported.update(
          dayOf(incident.createdAt),
          (n) => n + 1,
          ifAbsent: () => 1,
        );
        reportedTotal++;
        if (incident.categoryKey case final key?) {
          categories.update(key, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      final at = incident.resolvedAt;
      if (at != null && !at.toUtc().isBefore(since)) {
        resolved.update(dayOf(at), (n) => n + 1, ifAbsent: () => 1);
        resolvedTotal++;
        resolvedIds.add(incident.id!);
        resolveTimes.add(at.difference(incident.createdAt));
      }
    }

    final byResponder = <int, int>{};
    if (resolvedIds.isNotEmpty) {
      final tasks = await Task.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.incidentId.inSet(resolvedIds) &
            t.status.equals(TaskStatus.completed),
      );
      for (final task in tasks) {
        byResponder.update(
          task.assigneeMemberId,
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final people = byResponder.isEmpty
        ? <WorkspaceMember>[]
        : await WorkspaceMember.db.find(
            session,
            where: (t) =>
                t.workspaceId.equals(workspaceId) &
                t.id.inSet(byResponder.keys.toSet()),
          );
    final names = {for (final p in people) p.id!: p.displayName};

    List<NamedCount> top(Map<String, int> counts) {
      final entries = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return [
        for (final e in entries.take(5))
          NamedCount(name: e.key, count: e.value),
      ];
    }

    return AnalyticsSummary(
      days: [
        for (var i = 0; i < span; i++)
          DayCount(
            day: since.add(Duration(days: i)),
            reported: reported[since.add(Duration(days: i))] ?? 0,
            resolved: resolved[since.add(Duration(days: i))] ?? 0,
          ),
      ],
      categories: top(categories),
      responders: top({
        for (final e in byResponder.entries) names[e.key] ?? 'Member': e.value,
      }),
      reported: reportedTotal,
      resolved: resolvedTotal,
      averageResolveSeconds: resolveTimes.isEmpty
          ? null
          : resolveTimes.fold(0, (sum, d) => sum + d.inSeconds) ~/
                resolveTimes.length,
    );
  }

  /// Sends the work back to the same responder.
  Future<void> rejectResolution(
    Session session,
    int workspaceId,
    int incidentId,
    String reason,
  ) async {
    final admin = await _requireAdmin(session, workspaceId);
    final why = requireText(
      reason,
      field: 'The reason',
      minLength: 3,
      maxLength: 500,
    );
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      if (incident.status != IncidentStatus.resolved) {
        throw _conflict('There is no resolution waiting for review.');
      }
      final task = await Task.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.incidentId.equals(incidentId) &
            t.status.equals(TaskStatus.completed),
        orderBy: (t) => t.id.desc(),
        transaction: transaction,
      );
      if (task == null) throw WorkspaceGuard.notFound('Task');
      await Task.db.updateRow(
        session,
        task.copyWith(status: TaskStatus.inProgress, completedAt: null),
        transaction: transaction,
      );
      await refreshTaskCount(session, task.assigneeMemberId, transaction);
      await IncidentStateMachine.transition(
        session,
        incident.copyWith(resolvedAt: null),
        IncidentStatus.inProgress,
        eventType: 'rejected',
        message: 'Proof rejected: $why',
        publishAs: 'status_changed',
        actorMemberId: admin.id,
        taskId: task.id,
        transaction: transaction,
        events: events,
      );
    });
  }

  /// Corrects what the rules decided. An unassigned incident is assigned again.
  Future<void> updateTriage(
    Session session,
    int workspaceId,
    int incidentId,
    String categoryKey,
    Priority priority,
    String zoneName,
  ) async {
    final admin = await _requireAdmin(session, workspaceId);
    final category = await Category.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) & t.key.equals(categoryKey),
    );
    final zone = await Zone.db.findFirstRow(
      session,
      where: (t) => t.workspaceId.equals(workspaceId) & t.name.equals(zoneName),
    );
    if (category == null || zone == null) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'Choose a category and zone from the lists.',
      );
    }
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      const editable = {
        IncidentStatus.triaged,
        IncidentStatus.assigned,
        IncidentStatus.accepted,
        IncidentStatus.inProgress,
      };
      if (!editable.contains(incident.status)) {
        throw _conflict('This incident can no longer be changed.');
      }
      final updated = await Incident.db.updateRow(
        session,
        incident.copyWith(
          categoryKey: category.key,
          priority: priority,
          zoneName: zone.name,
          requiredSkills: category.defaultSkills,
          triageSource: TriageSource.manual,
          needsManualAssignment: false,
          updatedAt: DateTime.now(),
        ),
        transaction: transaction,
      );
      await IncidentStateMachine.record(
        session,
        updated,
        eventType: 'triaged',
        message:
            'Corrected: ${category.label}, ${priority.name} priority, '
            '${zone.name}',
        actorMemberId: admin.id,
        transaction: transaction,
      );
      events.add(EventBus.about('incident_triaged', updated));
    });
    await AssignmentService.assign(session, incidentId);
  }

  /// Treats a wrongly merged report as its own, and assigns it.
  Future<void> unmergeDuplicate(
    Session session,
    int workspaceId,
    int incidentId,
  ) async {
    final admin = await _requireAdmin(session, workspaceId);
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      final originalId = incident.duplicateOfId;
      if (originalId == null || incident.status != IncidentStatus.triaged) {
        throw _conflict('This report is not merged.');
      }
      final original = await lockIncident(
        session,
        workspaceId,
        originalId,
        transaction,
      );
      await Incident.db.updateRow(
        session,
        original.copyWith(duplicateCount: original.duplicateCount - 1),
        transaction: transaction,
      );
      final updated = await Incident.db.updateRow(
        session,
        incident.copyWith(duplicateOfId: null, updatedAt: DateTime.now()),
        transaction: transaction,
      );
      await IncidentStateMachine.record(
        session,
        updated,
        eventType: 'unmerged',
        message: 'Unmerged from report #$originalId',
        actorMemberId: admin.id,
        transaction: transaction,
      );
      events.add(EventBus.about('status_changed', updated));
    });
    await AssignmentService.assign(session, incidentId);
  }

  Future<Incident> _find(
    Session session,
    int workspaceId,
    int incidentId,
  ) async {
    final incident = await Incident.db.findFirstRow(
      session,
      where: (t) => t.id.equals(incidentId) & t.workspaceId.equals(workspaceId),
    );
    if (incident == null) throw WorkspaceGuard.notFound('Incident');
    return incident;
  }

  Future<WorkspaceMember> _requireAdmin(Session session, int workspaceId) =>
      WorkspaceGuard.requireRole(session, workspaceId, {MemberRole.admin});

  static RelayException _conflict(String message) =>
      RelayException(code: RelayErrorCode.conflict, message: message);
}
