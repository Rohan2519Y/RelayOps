import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Serverpod's local cache for the reads almost every call repeats: the
/// caller's membership and the workspace's categories, zones and skills.
///
/// It lives in this server instance's memory. When Redis links several
/// instances, clearing an entry here clears it on all of them ([listen]).
/// Reads inside a transaction never use it, so code that locks rows always
/// sees the database.
class ServerCache {
  /// Short, as the last resort: should a clear message to another instance get
  /// lost, an old role lasts no longer than this.
  static const memberLifetime = Duration(seconds: 15);

  /// Categories, zones and skills are only written when a workspace is made.
  static const rulesLifetime = Duration(minutes: 10);

  static String memberKey(int workspaceId, UuidValue authUserId) =>
      'member:$workspaceId:$authUserId';

  static String rulesKey(int workspaceId) => 'rules:$workspaceId';

  static const _channel = 'cache-clear';

  /// Clears entries when another instance says so. Call once at start.
  static Future<void> listen(Serverpod pod) async {
    if (pod.redisController == null) return;
    // Kept open for as long as the server runs.
    final session = await pod.createSession(enableLogging: false);
    session.messages.addListener(_channel, (message) async {
      if (message is! CacheClear) return;
      final key = message.key;
      key == null
          ? await session.caches.local.clear()
          : await session.caches.local.invalidateKey(key);
    });
  }

  static Future<void> _tellOthers(Session session, String? key) async {
    if (session.serverpod.redisController == null) return;
    try {
      await session.messages.postMessage(
        _channel,
        CacheClear(key: key),
        scope: MessageScope.global,
      );
    } catch (error, stackTrace) {
      // The entry still expires after [memberLifetime].
      session.log(
        'Other instances were not told to clear $key',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }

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
      await _tellOthers(session, key);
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
  static Future<void> clearAll(Session session) async {
    await session.caches.local.clear();
    await _tellOthers(session, null);
  }
}
