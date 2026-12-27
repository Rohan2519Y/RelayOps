import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/assignment_service.dart';
import '../services/event_bus.dart';
import '../services/server_cache.dart';
import '../services/incident_access.dart';
import '../services/incident_state_machine.dart';
import '../services/notifier.dart';
import '../services/support_service.dart';
import '../services/targets.dart';
import '../services/task_service.dart';
import '../services/triage_service.dart';
import '../services/workspace_guard.dart';
import '../util/rate_limiter.dart';
import '../util/validators.dart';

/// Reports: filing them, finding them and following them.
class IncidentEndpoint extends Endpoint {
  static const _createLimiter = AttemptLimiter(
    'report',
    limit: 10,
    window: Duration(minutes: 1),
  );

  static const _commentLimiter = AttemptLimiter(
    'comment',
    limit: 20,
    window: Duration(minutes: 1),
  );

  static const _supportLimiter = AttemptLimiter(
    'support',
    limit: 20,
    window: Duration(minutes: 1),
  );

  static const maxTextLength = 1000;
  static const maxCommentLength = 500;
  static const _titleLength = 60;
  static const _maxPageSize = 50;

  @override
  bool get requireLogin => true;

  /// The zones a report can be filed under.
  Future<List<String>> listZones(Session session, int workspaceId) async {
    await WorkspaceGuard.requireMember(session, workspaceId);
    final rules = await ServerCache.rules(session, workspaceId);
    return [for (final zone in rules.zones) zone.name];
  }

  /// Files a report.
  ///
  /// It is saved already sorted by the triage rules, then assigned. The
  /// save and the assignment commit separately, so a failed assignment never
  /// loses the report: the sweeper tries it again. Photos are attached
  /// afterwards for the same reason.
  Future<Incident> createIncident(
    Session session,
    int workspaceId,
    String text,
    String zoneName,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final cleanText = requireText(
      text,
      field: 'The report',
      minLength: 3,
      maxLength: maxTextLength,
    );
    final rules = await ServerCache.rules(session, workspaceId);
    final zone = rules.zones.where((z) => z.name == zoneName).firstOrNull;
    if (zone == null) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'Choose a zone from the list.',
      );
    }
    await _createLimiter.acquire(session, member.authUserId.toString());

    final firstLine = cleanText.split('\n').first;
    var incident = await TriageService.createTriaged(
      session,
      Incident(
        workspaceId: workspaceId,
        reporterMemberId: member.id!,
        title: firstLine.length > _titleLength
            ? '${firstLine.substring(0, _titleLength - 1)}…'
            : firstLine,
        description: cleanText,
        rawText: cleanText,
        zoneName: zone.name,
        requiredSkills: [],
        photoUrls: [],
      ),
      actorMemberId: member.id!,
    );
    if (incident.duplicateOfId != null) return incident;
    try {
      incident = await AssignmentService.assign(
        session,
        incident.id!,
        workspaceId: workspaceId,
      );
    } catch (error, stackTrace) {
      // The report is saved; the sweeper tries assigning again.
      session.log(
        'Assignment failed for incident ${incident.id}',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
    return incident;
  }

  /// The incidents the caller may see.
  ///
  /// Newest first, or oldest first with [oldestFirst]. Pass the last id
  /// received as [beforeId] for the next page. [search] keeps incidents whose
  /// title or text contains it.
  /// Admins see the workspace; others see their own reports, and responders
  /// also the incidents assigned to them. [needsAttention] keeps only those
  /// waiting for an admin to assign or verify, [overdue] only open ones past
  /// their target time.
  Future<List<Incident>> listIncidents(
    Session session,
    int workspaceId, {
    int? beforeId,
    int? limit,
    IncidentStatus? status,
    Priority? priority,
    String? zoneName,
    String? categoryKey,
    bool? needsAttention,
    bool? overdue,
    String? search,
    bool? oldestFirst,
  }) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final term = _searchPattern(search);
    return Incident.db.find(
      session,
      where: (t) {
        var where = t.workspaceId.equals(workspaceId);
        if (beforeId != null) {
          where =
              where & (oldestFirst == true ? t.id > beforeId : t.id < beforeId);
        }
        if (term != null) {
          where = where & (t.title.ilike(term) | t.description.ilike(term));
        }
        if (status != null) where = where & t.status.equals(status);
        if (priority != null) where = where & t.priority.equals(priority);
        if (zoneName != null) where = where & t.zoneName.equals(zoneName);
        if (categoryKey != null) {
          where = where & t.categoryKey.equals(categoryKey);
        }
        if (needsAttention == true) {
          where =
              where &
              (t.status.equals(IncidentStatus.resolved) |
                  (t.status.equals(IncidentStatus.triaged) &
                      t.needsManualAssignment.equals(true)));
        }
        if (overdue == true) {
          where =
              where &
              t.status.inSet(openIncidentStatuses) &
              t.duplicateOfId.equals(null) &
              (t.dueAt < DateTime.now());
        }
        if (member.role == MemberRole.admin) return where;
        final own = t.reporterMemberId.equals(member.id!);
        if (member.role != MemberRole.responder) return where & own;
        return where & (own | IncidentAccess.assignedTo(member, t));
      },
      orderBy: (t) => oldestFirst == true ? t.id : t.id.desc(),
      limit: (limit ?? 20).clamp(1, _maxPageSize),
    );
  }

  /// `%text%` for a case-insensitive "contains", or null for no search.
  static String? _searchPattern(String? search) {
    final text = search?.trim() ?? '';
    if (text.isEmpty) return null;
    final short = text.length > 60 ? text.substring(0, 60) : text;
    final escaped = short.replaceAllMapped(
      RegExp(r'[\\%_]'),
      (match) => '\\${match[0]}',
    );
    return '%$escaped%';
  }

  /// One incident with its history, and what the caller may do with it.
  Future<IncidentDetail> getIncident(
    Session session,
    int workspaceId,
    int incidentId,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final incident = await IncidentAccess.requireVisible(
      session,
      member,
      incidentId,
    );
    // Everything else depends only on the incident, so it is read in
    // parallel: one round trip instead of four. The timeline carries the
    // actor names through a join.
    final (timeline, tasks, people, original) = await (
      session.db.unsafeQuery(
        '''
        SELECT e."eventType" AS type, e.message, e."createdAt" AS at,
               m."displayName" AS actor
        FROM timeline_event e
        LEFT JOIN workspace_member m ON m.id = e."actorMemberId"
        WHERE e."workspaceId" = @workspace AND e."incidentId" = @incident
        ORDER BY e.id
        ''',
        parameters: QueryParameters.named({
          'workspace': workspaceId,
          'incident': incidentId,
        }),
      ),
      Task.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) & t.incidentId.equals(incidentId),
        orderBy: (t) => t.id.desc(),
      ),
      WorkspaceMember.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.id.inSet({
              incident.reporterMemberId,
              ?incident.assignedMemberId,
            }),
      ),
      incident.duplicateOfId == null
          ? Future<Incident?>.value()
          : Incident.db.findFirstRow(
              session,
              where: (t) =>
                  t.id.equals(incident.duplicateOfId!) &
                  t.workspaceId.equals(workspaceId),
            ),
    ).wait;
    final names = {for (final p in people) p.id!: p.displayName};

    final isAdmin = member.role == MemberRole.admin;
    final task = tasks
        .where((t) => isAdmin || t.assigneeMemberId == member.id)
        .firstOrNull;
    // A reopened incident starts with no proof; the old photos belong to the
    // earlier attempt.
    final showProof = !const {
      IncidentStatus.triaged,
      IncidentStatus.assigned,
      IncidentStatus.accepted,
    }.contains(incident.status);
    final proof = showProof
        ? tasks.where((t) => t.proofPhotoUrls.isNotEmpty).firstOrNull
        : null;
    final open =
        incident.status != IncidentStatus.reported &&
        (incident.status == IncidentStatus.triaged ||
            openTaskStatuses.contains(tasks.firstOrNull?.status)) &&
        incident.status != IncidentStatus.cancelled;

    return IncidentDetail(
      incident: incident,
      reporterName: names[incident.reporterMemberId] ?? 'Member',
      assigneeName: names[incident.assignedMemberId],
      timeline: [
        for (final row in timeline)
          if (row.toColumnMap() case final event)
            TimelineEntry(
              eventType: event['type'] as String,
              message: event['message'] as String,
              actorName: event['actor'] as String?,
              createdAt: event['at'] as DateTime,
            ),
      ],
      task: task,
      isAssignee:
          task != null &&
          task.assigneeMemberId == member.id &&
          member.role == MemberRole.responder,
      originalStatus: original?.status,
      proofCount: proof?.proofPhotoUrls.length ?? 0,
      resolutionNote: proof?.resolutionNote,
      canCancel: IncidentAccess.canCancel(member, incident),
      canAddPhoto: IncidentAccess.canAddPhoto(member, incident),
      canAssign: isAdmin && open && incident.duplicateOfId == null,
      canReview: isAdmin && incident.status == IncidentStatus.resolved,
      canEditTriage: isAdmin && open,
      canReopen:
          isAdmin &&
          (incident.status == IncidentStatus.verified ||
              incident.status == IncidentStatus.cancelled),
      canRate:
          incident.reporterMemberId == member.id &&
          incident.status == IncidentStatus.verified,
      canComment: true,
      canUnmerge:
          isAdmin &&
          incident.duplicateOfId != null &&
          incident.status == IncidentStatus.triaged,
    );
  }

  /// Open problems in [zoneName] that others reported, so that someone with the
  /// same one can join it (see [supportIncident]). Any member may ask, and gets
  /// the title and progress but not the text, the photos or the people.
  Future<List<NearbyProblem>> listNearby(
    Session session,
    int workspaceId,
    String zoneName,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    return SupportService.nearby(session, member, zoneName);
  }

  /// Joins a problem someone else reported: "Me too". Returns how many people have the problem now.
  Future<int> supportIncident(
    Session session,
    int workspaceId,
    int incidentId,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    await _supportLimiter.acquire(session, member.authUserId.toString());
    return SupportService.join(session, member, incidentId);
  }

  /// Rates the finished work: the reporter's stars, from 1 to 5. They can change them.
  Future<void> rateIncident(
    Session session,
    int workspaceId,
    int incidentId,
    int stars,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    if (stars < 1 || stars > 5) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'Choose 1 to 5 stars.',
      );
    }
    await _commentLimiter.acquire(session, member.authUserId.toString());
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      // Someone else's report is "not found", as everywhere.
      if (incident.reporterMemberId != member.id) {
        throw WorkspaceGuard.notFound('Incident');
      }
      if (incident.status != IncidentStatus.verified) {
        throw RelayException(
          code: RelayErrorCode.conflict,
          message: 'You can rate the work once it has been checked.',
        );
      }
      if (incident.rating == stars) return;
      final rated = await Incident.db.updateRow(
        session,
        incident.copyWith(rating: stars, updatedAt: DateTime.now()),
        transaction: transaction,
      );
      await IncidentStateMachine.record(
        session,
        rated,
        eventType: 'rated',
        message: 'Rated $stars out of 5',
        actorMemberId: member.id,
        transaction: transaction,
      );
      events.add(EventBus.about('incident_rated', rated));
    });
  }

  /// A short note on the incident, shown to everyone who can see it.
  Future<void> addComment(
    Session session,
    int workspaceId,
    int incidentId,
    String text,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final incident = await IncidentAccess.requireVisible(
      session,
      member,
      incidentId,
    );
    final clean = requireText(
      text,
      field: 'The comment',
      minLength: 1,
      maxLength: maxCommentLength,
    );
    await _commentLimiter.acquire(session, member.authUserId.toString());
    await EventBus.transaction(session, (transaction, events) async {
      await IncidentStateMachine.record(
        session,
        incident,
        eventType: 'comment',
        message: clean,
        actorMemberId: member.id,
        transaction: transaction,
      );
      events.add(EventBus.about('comment_added', incident, current: false));
      final assignee = incident.assignedMemberId;
      await Notifier.tell(
        session,
        incident,
        NoticeType.comment,
        members: {incident.reporterMemberId, ?assignee},
        admins: assignee == null,
        actorMemberId: member.id,
        detail: clean,
        transaction: transaction,
        events: events,
      );
    });
  }

  /// Cancels a report.
  ///
  /// Cancelling ends any open task. Reports that were merged into this one
  /// stand on their own again.
  Future<void> cancelIncident(
    Session session,
    int workspaceId,
    int incidentId,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final released = await EventBus.transaction(session, (
      transaction,
      events,
    ) async {
      await lockIncident(session, workspaceId, incidentId, transaction);
      final incident = await IncidentAccess.requireVisible(
        session,
        member,
        incidentId,
        transaction: transaction,
      );
      if (!IncidentAccess.canCancel(member, incident)) {
        throw RelayException(
          code: RelayErrorCode.forbidden,
          message: 'This incident can no longer be cancelled by you.',
        );
      }
      await closeOpenTasks(session, incident, transaction);
      await IncidentStateMachine.transition(
        session,
        incident.copyWith(assignedMemberId: null),
        IncidentStatus.cancelled,
        eventType: 'cancelled',
        message: 'Cancelled',
        publishAs: 'status_changed',
        actorMemberId: member.id,
        memberId: incident.assignedMemberId,
        transaction: transaction,
        events: events,
      );

      if (incident.duplicateOfId case final originalId?) {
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
      }

      final duplicates = await Incident.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.duplicateOfId.equals(incidentId) &
            t.status.equals(IncidentStatus.triaged),
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
      for (final duplicate in duplicates) {
        final freed = await Incident.db.updateRow(
          session,
          duplicate.copyWith(
            duplicateOfId: null,
            updatedAt: DateTime.now(),
          ),
          transaction: transaction,
        );
        await IncidentStateMachine.record(
          session,
          freed,
          eventType: 'unmerged',
          message: 'The earlier report was cancelled. Handled on its own.',
          transaction: transaction,
        );
        events.add(EventBus.about('status_changed', freed));
      }
      return [for (final duplicate in duplicates) duplicate.id!];
    });
    for (final id in released) {
      await AssignmentService.assign(session, id);
    }
  }
}
