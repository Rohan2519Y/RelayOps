import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/assignment_rules.dart';
import '../services/assignment_service.dart';
import '../services/event_bus.dart';
import '../services/repeats.dart';
import '../services/server_cache.dart';
import '../services/incident_state_machine.dart';
import '../services/targets.dart';
import '../services/task_service.dart';
import '../seed/demo_seed.dart';
import '../services/workspace_guard.dart';
import '../util/rate_limiter.dart';
import '../util/validators.dart';
import 'member_endpoint.dart';

/// The dashboard and the decisions only an admin makes.
class AdminEndpoint extends Endpoint {
  static const _averageOver = 200;

  static const _resetLimiter = AttemptLimiter(
    'demo-reset',
    limit: 2,
    window: Duration(minutes: 1),
  );

  @override
  bool get requireLogin => true;

  /// The counters at the top of the admin's screen.
  Future<DashboardSummary> dashboardSummary(
    Session session,
    int workspaceId,
  ) async {
    await _requireAdmin(session, workspaceId);
    // One query: the counts in one pass over the open and resolved reports
    // (the workspace and status index), and the averages over the newest
    // reports. No rows travel to the server however large the workspace is.
    final averages = await session.db.unsafeQuery(
      '''
      WITH recent AS (
        SELECT id, "createdAt", "resolvedAt", "dueAt" FROM incident
        WHERE "workspaceId" = @workspace
        ORDER BY id DESC LIMIT @limit
      ), counts AS (
        SELECT
          count(*) FILTER (WHERE status = ANY(@open) AND "duplicateOfId" IS NULL)
            AS open,
          count(*) FILTER (WHERE status = ANY(@open) AND "duplicateOfId" IS NULL
            AND priority = 'critical') AS critical,
          count(*) FILTER (WHERE status = 'triaged' AND "needsManualAssignment")
            AS unassigned,
          count(*) FILTER (WHERE status = 'resolved') AS to_verify,
          count(*) FILTER (WHERE status = ANY(@open) AND "duplicateOfId" IS NULL
            AND "dueAt" < @now) AS overdue
        FROM incident
        WHERE "workspaceId" = @workspace
          AND status = ANY(@open || ARRAY['resolved'])
      )
      SELECT counts.*,
        (SELECT avg(extract(epoch FROM (first_task.at - recent."createdAt")))::float8
           FROM recent JOIN (
             SELECT "incidentId", min("assignedAt") AS at FROM task
             WHERE "workspaceId" = @workspace AND "incidentId" IN (SELECT id FROM recent)
             GROUP BY "incidentId"
           ) first_task ON first_task."incidentId" = recent.id) AS assign_seconds,
        (SELECT avg(extract(epoch FROM ("resolvedAt" - "createdAt")))::float8
           FROM recent WHERE "resolvedAt" IS NOT NULL) AS resolve_seconds,
        (SELECT 100.0 * avg(("resolvedAt" <= "dueAt")::int)::float8
           FROM recent WHERE "resolvedAt" IS NOT NULL) AS on_time
      FROM counts
      ''',
      parameters: QueryParameters.named({
        'workspace': workspaceId,
        'limit': _averageOver,
        'now': DateTime.now().toUtc(),
        'open': [for (final status in openIncidentStatuses) status.name],
      }),
    );
    int? rounded(Object? value) =>
        value == null ? null : (value as num).round();
    final row = averages.first.toColumnMap();

    return DashboardSummary(
      open: row['open'] as int,
      critical: row['critical'] as int,
      needsAssignment: row['unassigned'] as int,
      toVerify: row['to_verify'] as int,
      averageAssignSeconds: rounded(row['assign_seconds']),
      averageResolveSeconds: rounded(row['resolve_seconds']),
      overdue: row['overdue'] as int,
      onTimePercent: rounded(row['on_time']),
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
    await _resetLimiter.acquire(
      session,
      '${session.authenticated?.userIdentifier}',
    );
    await DemoSeed.reset(session, workspaceId);
  }

  /// The categories, zones and skills to choose from.
  Future<WorkspaceMetadata> workspaceMetadata(
    Session session,
    int workspaceId,
  ) async {
    await _requireAdmin(session, workspaceId);
    final rules = await ServerCache.rules(session, workspaceId);
    return WorkspaceMetadata(
      categories: [
        for (final c in rules.categories) Option(key: c.key, label: c.label),
      ],
      zones: [for (final z in rules.zones) z.name],
      skills: [
        for (final s in rules.skills) Option(key: s.key, label: s.label),
      ],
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

  /// Gives the incident to a chosen responder.
  ///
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

  /// Accepts the finished work. The reporter can rate it afterwards.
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
          rating: null,
          // The work starts over, and so does its time.
          dueAt: Targets.dueAt(DateTime.now(), incident.priority),
          overdueAt: null,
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

    // Everything is counted in Postgres in one query, so the cost does not
    // grow with the rows in the window and no rows are read into Dart. The
    // repeat problems have a window of their own and are read alongside.
    final repeating = Repeats.list(session, workspaceId);
    final counting = session.db.unsafeQuery(
      '''
      WITH win AS (
        SELECT id, "createdAt", "resolvedAt", "categoryKey", "zoneName", rating
        FROM incident
        WHERE "workspaceId" = @workspace
          AND ("createdAt" >= @since OR "resolvedAt" >= @since)
      )
      SELECT 'reported' AS kind, date_trunc('day', "createdAt") AS day,
             NULL::text AS name, count(*) AS n, NULL::float8 AS seconds
      FROM win WHERE "createdAt" >= @since GROUP BY 2
      UNION ALL
      SELECT 'resolved', date_trunc('day', "resolvedAt"), NULL, count(*),
             sum(extract(epoch FROM "resolvedAt" - "createdAt"))::float8
      FROM win WHERE "resolvedAt" >= @since GROUP BY 2
      UNION ALL
      SELECT 'rating', NULL, NULL, count(*), sum(rating)::float8
      FROM win WHERE "resolvedAt" >= @since AND rating IS NOT NULL
      HAVING count(*) > 0
      UNION ALL
      SELECT 'category', NULL, "categoryKey", count(*), NULL
      FROM win WHERE "createdAt" >= @since AND "categoryKey" IS NOT NULL
      GROUP BY 3
      UNION ALL
      SELECT 'zone', NULL, "zoneName", count(*), NULL
      FROM win WHERE "createdAt" >= @since AND "zoneName" IS NOT NULL
      GROUP BY 3
      UNION ALL
      SELECT 'responder', NULL, m."displayName", count(*), NULL
      FROM win
      JOIN task t ON t."incidentId" = win.id AND t."workspaceId" = @workspace
        AND t.status = 'completed'
      JOIN workspace_member m ON m.id = t."assigneeMemberId"
      WHERE win."resolvedAt" >= @since
      GROUP BY m.id, m."displayName"
      ''',
      parameters: QueryParameters.named({
        'workspace': workspaceId,
        'since': since,
      }),
    );
    final (rows, repeats) = await (counting, repeating).wait;
    final reported = <DateTime, int>{};
    final resolved = <DateTime, int>{};
    final categories = <String, int>{};
    final zones = <String, int>{};
    final byResponder = <String, int>{};
    var reportedTotal = 0;
    var resolvedTotal = 0;
    var resolveSeconds = 0.0;
    var ratings = 0;
    var stars = 0.0;
    for (final row in rows) {
      final map = row.toColumnMap();
      final n = map['n'] as int;
      DateTime day() {
        final d = (map['day'] as DateTime);
        return DateTime.utc(d.year, d.month, d.day);
      }

      switch (map['kind']) {
        case 'reported':
          reported[day()] = n;
          reportedTotal += n;
        case 'resolved':
          resolved[day()] = n;
          resolvedTotal += n;
          resolveSeconds += map['seconds'] as double;
        case 'rating':
          ratings = n;
          stars = map['seconds'] as double;
        case 'category':
          categories[map['name'] as String] = n;
        case 'zone':
          zones[map['name'] as String] = n;
        case 'responder':
          byResponder.update(
            map['name'] as String,
            (old) => old + n,
            ifAbsent: () => n,
          );
      }
    }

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
      zones: top(zones),
      responders: top(byResponder),
      reported: reportedTotal,
      resolved: resolvedTotal,
      averageResolveSeconds: resolvedTotal == 0
          ? null
          : resolveSeconds ~/ resolvedTotal,
      averageRating: ratings == 0 ? null : stars / ratings,
      ratings: ratings,
      repeats: repeats,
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
        Targets.apply(incident, priority).copyWith(
          categoryKey: category.key,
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
      final counted = await Incident.db.updateRow(
        session,
        original.copyWith(
          duplicateCount: original.duplicateCount - 1,
          updatedAt: DateTime.now(),
        ),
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
      events
        ..add(EventBus.about('status_changed', counted))
        ..add(EventBus.about('status_changed', updated));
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
