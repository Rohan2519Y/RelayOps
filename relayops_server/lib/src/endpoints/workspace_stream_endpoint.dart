import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/event_bus.dart';
import '../services/workspace_guard.dart';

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
      changed:
          since == null || await _changedSince(session, workspaceId, since),
    );

    await for (final event in events) {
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
    int workspaceId,
    DateTime since,
  ) async {
    final newer = await Incident.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) &
          (t.updatedAt > since.subtract(const Duration(seconds: 2))),
    );
    return newer != null;
  }
}
