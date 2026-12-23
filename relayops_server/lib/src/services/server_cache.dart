import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Serverpod's local cache for the reads almost every call repeats: the
/// caller's membership and the workspace's categories, zones and skills.
///
/// It lives in this server instance's memory. Reads inside a transaction
/// never use it, so code that locks rows always sees the database.
class ServerCache {
  /// Short, because a role change must reach every instance quickly. On this
  /// instance a write clears the entry at once and again after it commits.
  static const memberLifetime = Duration(seconds: 15);

  /// Categories, zones and skills are only written when a workspace is made.
  static const rulesLifetime = Duration(minutes: 10);

  static String memberKey(int workspaceId, UuidValue authUserId) =>
      'member:$workspaceId:$authUserId';

  static String rulesKey(int workspaceId) => 'rules:$workspaceId';

  static final _afterCommit = Expando<Set<String>>();

  static Future<WorkspaceMember?> member(
    Session session,
    int workspaceId,
    UuidValue authUserId,
  ) => session.caches.local.get<WorkspaceMember>(
    memberKey(workspaceId, authUserId),
  );

  static Future<void> putMember(Session session, WorkspaceMember member) =>
      session.caches.local.put(
        memberKey(member.workspaceId, member.authUserId),
        member,
        lifetime: memberLifetime,
      );

  /// Call on every write to a member. The entry is cleared now, and again
  /// when [EventBus.transaction] commits, in case a read in between put the
  /// old row back.
  static Future<void> forgetMember(
    Session session,
    WorkspaceMember member,
  ) async {
    final key = memberKey(member.workspaceId, member.authUserId);
    (_afterCommit[session] ??= {}).add(key);
    await session.caches.local.invalidateKey(key);
  }

  /// Clears what [forgetMember] marked during this session's transaction.
  static Future<void> afterCommit(Session session) async {
    final keys = _afterCommit[session];
    if (keys == null) return;
    _afterCommit[session] = null;
    for (final key in keys) {
      await session.caches.local.invalidateKey(key);
    }
  }

  static Future<WorkspaceRules> rules(Session session, int workspaceId) async {
    final key = rulesKey(workspaceId);
    final cached = await session.caches.local.get<WorkspaceRules>(key);
    if (cached != null) return cached;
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
    final rules = WorkspaceRules(
      categories: categories,
      zones: zones,
      skills: skills,
    );
    await session.caches.local.put(key, rules, lifetime: rulesLifetime);
    return rules;
  }

  /// After the demo reset, which rewrites members in bulk.
  static Future<void> clearAll(Session session) => session.caches.local.clear();
}
