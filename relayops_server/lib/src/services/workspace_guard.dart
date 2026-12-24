import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'server_cache.dart';

/// The single place where access to a workspace is decided.
///
/// Every endpoint method that takes a workspace, incident or task id calls this
/// first. The caller's identity comes from the session, never from the client.
class WorkspaceGuard {
  /// The signed-in user's id.
  static UuidValue requireUser(Session session) {
    final authentication = session.authenticated;
    if (authentication == null) {
      throw RelayException(
        code: RelayErrorCode.forbidden,
        message: 'Please sign in.',
      );
    }
    return authentication.authUserId;
  }

  /// The caller's membership in the workspace.
  ///
  /// Throws "not found" for non-members, so that a caller cannot learn whether
  /// another workspace exists.
  ///
  /// Outside a transaction the row may come from the server cache
  /// ([ServerCache]), so use only its id and role. Pass [fresh] to read the
  /// task count, availability, skills or zone.
  static Future<WorkspaceMember> requireMember(
    Session session,
    int workspaceId, {
    Transaction? transaction,
    bool fresh = false,
  }) async {
    final authUserId = requireUser(session);
    final cacheable = transaction == null;
    if (cacheable && !fresh) {
      final cached = await ServerCache.member(session, workspaceId, authUserId);
      if (cached != null) return cached;
    }
    final member = await WorkspaceMember.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) & t.authUserId.equals(authUserId),
      transaction: transaction,
    );
    if (member == null) throw notFound('Workspace');
    if (cacheable) await ServerCache.putMember(session, member);
    return member;
  }

  static Future<WorkspaceMember> requireRole(
    Session session,
    int workspaceId,
    Set<MemberRole> roles, {
    Transaction? transaction,
    bool fresh = false,
  }) async {
    final member = await requireMember(
      session,
      workspaceId,
      transaction: transaction,
      fresh: fresh,
    );
    if (!roles.contains(member.role)) {
      throw RelayException(
        code: RelayErrorCode.forbidden,
        message: 'Your role does not allow this.',
      );
    }
    return member;
  }

  static RelayException notFound(String what) => RelayException(
    code: RelayErrorCode.notFound,
    message: '$what not found.',
  );
}
