import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/event_bus.dart';
import '../services/workspace_guard.dart';

class WorkspaceStreamEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Changes as they happen. Admins get all of them; others only those about
  /// their own reports and tasks. The first event, "connected", tells the
  /// client to read the current state.
  Stream<WorkspaceEvent> watchWorkspace(
    Session session,
    int workspaceId,
  ) async* {
    var member = await WorkspaceGuard.requireMember(session, workspaceId);
    final events = session.messages.createStream<WorkspaceEvent>(
      EventBus.channel(workspaceId),
    );
    yield WorkspaceEvent(eventType: 'connected', workspaceId: workspaceId);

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
          event.reporterMemberId == member.id ||
          event.memberId == member.id) {
        yield event;
      }
    }
  }
}
