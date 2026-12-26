import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'event_bus.dart';

/// Writes the notices in people's notification lists.
///
/// They are saved in the transaction of the change they are about, so there is
/// never one without the other, and sent over the live stream once it commits.
/// However many people are told, it is a single statement: Postgres finds the
/// readers itself.
class Notifier {
  /// Older notices are deleted by the sweeper.
  static const keepFor = Duration(days: 30);

  static const _maxDetail = 200;

  /// Tells [members], with [admins] every admin, with [alsoMerged] those whose
  /// report was merged into this one, and with [supporters] those who said "Me
  /// too". Never the person who did it. Only the first two and admins may open
  /// this report: a merged reporter is sent to their own, and a supporter's
  /// notice opens nothing.
  static Future<void> tell(
    Session session,
    Incident incident,
    NoticeType type, {
    required Transaction transaction,
    required Events events,
    Set<int> members = const {},
    bool admins = false,
    bool alsoMerged = false,
    bool supporters = false,
    int? actorMemberId,
    String? detail,
  }) async {
    final rows = await session.db.unsafeQuery(
      '''
      INSERT INTO notice ("workspaceId", "memberId", "incidentId", type, title,
                          "actorName", detail, "isRead", "canOpen", "createdAt")
      SELECT m."workspaceId", m.id,
             CASE WHEN m.id = ANY(@members) OR m.role = 'admin' THEN @incident
                  ELSE coalesce(own.id, @incident) END,
             @type, @title,
             (SELECT a."displayName" FROM workspace_member a WHERE a.id = @actor),
             @detail, false,
             m.id = ANY(@members) OR m.role = 'admin' OR own.id IS NOT NULL,
             @now
      FROM workspace_member m
      LEFT JOIN (
        SELECT "reporterMemberId" AS member, min(id) AS id FROM incident
        WHERE @merged AND "workspaceId" = @workspace
          AND "duplicateOfId" = @incident
        GROUP BY 1
      ) own ON own.member = m.id
      WHERE m."workspaceId" = @workspace
        AND m.id IS DISTINCT FROM @actor
        AND (m.id = ANY(@members)
          OR (@admins AND m.role = 'admin')
          OR own.id IS NOT NULL
          OR (@supporters AND m.id IN (
            SELECT "memberId" FROM incident_support
            WHERE "incidentId" = @incident)))
      RETURNING id, "memberId", "incidentId", "actorName", "canOpen"
      ''',
      parameters: QueryParameters.named({
        'workspace': incident.workspaceId,
        'incident': incident.id,
        'type': type.name,
        'title': incident.title,
        'detail': _short(detail),
        'actor': actorMemberId,
        'members': members.toList(),
        'admins': admins,
        'merged': alsoMerged,
        'supporters': supporters,
        'now': DateTime.now().toUtc(),
      }),
      transaction: transaction,
    );
    if (rows.isEmpty) return;
    events.add(
      WorkspaceEvent(
        eventType: 'notice',
        workspaceId: incident.workspaceId,
        notices: [
          for (final row in rows)
            if (row.toColumnMap() case final saved)
              Notice(
                id: saved['id'] as int,
                workspaceId: incident.workspaceId,
                memberId: saved['memberId'] as int,
                incidentId: saved['incidentId'] as int,
                type: type,
                title: incident.title,
                actorName: saved['actorName'] as String?,
                canOpen: saved['canOpen'] as bool,
                detail: _short(detail),
              ),
        ],
      ),
    );
  }

  static String? _short(String? text) =>
      text == null || text.length <= _maxDetail
      ? text
      : '${text.substring(0, _maxDetail - 1)}…';

  /// Who hears about each step an incident takes. [affectedMemberId] is the
  /// responder who had the task, when the step took it away from them.
  static Future<void> onTransition(
    Session session,
    Incident incident,
    String eventType, {
    required String message,
    required Transaction transaction,
    required Events events,
    int? actorMemberId,
    int? affectedMemberId,
  }) async {
    Future<void> send(
      NoticeType type, {
      Set<int> members = const {},
      bool admins = false,
      bool alsoMerged = false,
      bool? supporters,
      String? detail,
    }) => tell(
      session,
      incident,
      type,
      members: members,
      admins: admins,
      alsoMerged: alsoMerged,
      supporters: supporters ?? alsoMerged,
      detail: detail,
      actorMemberId: actorMemberId,
      transaction: transaction,
      events: events,
    );
    final reporter = {incident.reporterMemberId};
    final assignee = {?incident.assignedMemberId};
    final affected = {?affectedMemberId};

    /// What the person wrote, without the word in front of it.
    String written() => message.substring(message.indexOf(': ') + 2);

    switch (eventType) {
      case 'assigned':
        await send(NoticeType.taskAssigned, members: assignee);
      case 'reassigned':
        await send(NoticeType.taskTaken, members: affected);
      case 'timed_out':
        await send(NoticeType.taskTimedOut, members: affected);
      case 'accepted':
        await send(
          NoticeType.reportAccepted,
          members: reporter,
          alsoMerged: true,
        );
      case 'resolved':
        await send(NoticeType.reportFixed, members: reporter, alsoMerged: true);
        await send(NoticeType.toVerify, admins: true, detail: written());
      case 'verified':
        await send(
          NoticeType.reportVerified,
          members: reporter,
          alsoMerged: true,
        );
        await send(NoticeType.workVerified, members: assignee);
      case 'rejected':
        await send(
          NoticeType.workRejected,
          members: assignee,
          detail: written(),
        );
      case 'reopened':
        await send(
          NoticeType.reportReopened,
          members: reporter,
          alsoMerged: true,
          detail: written(),
        );
      case 'cancelled':
        // Reports merged into this one go on by themselves.
        await send(
          NoticeType.reportCancelled,
          members: reporter,
          supporters: true,
        );
        if (affected.isNotEmpty) {
          await send(NoticeType.taskCancelled, members: affected);
        }
    }
  }
}
