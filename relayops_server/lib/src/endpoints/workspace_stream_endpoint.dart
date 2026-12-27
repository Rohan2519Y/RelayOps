import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/event_bus.dart';
import '../services/workspace_guard.dart';

/// The live connection that keeps open screens up to date.
class WorkspaceStreamEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Changes as they happen. Admins get all of them; others only those about
  /// their own reports and tasks. The first event, "connected", tells the
  /// client to read the current state. With [since], the `loadedAt` of what the
  /// client already has, it says whether that is needed at all.
  Stream<WorkspaceEvent> watchWorkspace(
    Session session,
    int workspaceId, {
    DateTime? since,
  }) async* {
    var member = await WorkspaceGuard.requireMember(session, workspaceId);
    final events = session.messages.createStream<WorkspaceEvent>(
      EventBus.channel(workspaceId),
    );
    // Asked after subscribing, so no change can fall in between.
    yield WorkspaceEvent(
      eventType: 'connected',
      workspaceId: workspaceId,
      changed: since == null || await _changedSince(session, member, since),
    );

    await for (final event in events) {
      if (event.notices case final notices?) {
        // Private, also from admins: each reader gets their own.
        final mine = [
          for (final notice in notices)
            if (notice.memberId == member.id) notice,
        ];
        if (mine.isNotEmpty) yield event.copyWith(notices: mine);
        continue;
      }
      // Every report was replaced, and roles were put back: all must reload.
      if (event.eventType == 'demo_reset') {
        member = await WorkspaceGuard.requireMember(
          session,
          workspaceId,
          fresh: true,
        );
        yield event;
        continue;
      }
      // The role may have changed, so read it again before deciding. Any
      // event about this member can carry a role change, not only the
      // availability one. A removed member makes requireMember throw, which
      // ends the stream.
      if (event.memberId == member.id) {
        member = await WorkspaceGuard.requireMember(
          session,
          workspaceId,
          fresh: true,
        );
      }
      if (member.role == MemberRole.admin ||
          event.reporterMemberId == member.id) {
        yield event;
      } else if (event.memberId == member.id) {
        // They may have just lost this task, and with it the report.
        yield event.copyWith(incident: null);
      }
    }
  }

  /// A little earlier than asked, for changes that were still being saved.
  static Future<bool> _changedSince(
    Session session,
    WorkspaceMember member,
    DateTime since,
  ) async {
    final from = since.subtract(const Duration(seconds: 2));
    final (incident, notice) = await (
      Incident.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(member.workspaceId) & (t.updatedAt > from),
      ),
      Notice.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(member.workspaceId) &
            t.memberId.equals(member.id!) &
            (t.createdAt > from),
      ),
    ).wait;
    return incident != null || notice != null;
  }
}
