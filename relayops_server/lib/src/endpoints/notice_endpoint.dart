import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/workspace_guard.dart';

/// The caller's own notification list. Nobody can read another member's.
class NoticeEndpoint extends Endpoint {
  static const pageSize = 30;

  /// The badge says "99+" from here on, so there is no need to count further.
  static const _countTo = 100;

  @override
  bool get requireLogin => true;

  /// The caller's notices, newest first. Pass the last id received as [beforeId] for the next page.
  Future<List<Notice>> listNotices(
    Session session,
    int workspaceId, {
    int? beforeId,
  }) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    return Notice.db.find(
      session,
      where: (t) {
        final mine =
            t.workspaceId.equals(workspaceId) & t.memberId.equals(member.id!);
        return beforeId == null ? mine : mine & (t.id < beforeId);
      },
      orderBy: (t) => t.id.desc(),
      limit: pageSize,
    );
  }

  /// How many notices the caller has not read.
  Future<int> unreadCount(Session session, int workspaceId) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    return Notice.db.count(
      session,
      where: (t) => t.memberId.equals(member.id!) & t.isRead.equals(false),
      limit: _countTo,
    );
  }

  /// Marks one notice, or all of them up to [upToId], so that one that arrives
  /// in the same moment stays unread. Returns how many are left.
  Future<int> markRead(
    Session session,
    int workspaceId, {
    int? noticeId,
    int? upToId,
  }) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    if (noticeId == null && upToId == null) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'Say which notifications were read.',
      );
    }
    await Notice.db.updateWhere(
      session,
      where: (t) {
        final unread =
            t.memberId.equals(member.id!) &
            t.workspaceId.equals(workspaceId) &
            t.isRead.equals(false);
        return unread &
            (noticeId != null ? t.id.equals(noticeId) : t.id <= upToId!);
      },
      columnValues: (t) => [t.isRead(true)],
    );
    return unreadCount(session, workspaceId);
  }
}
