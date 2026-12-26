import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../client.dart';
import '../../core/cache.dart';
import '../workspace/workspace_providers.dart';

/// How many notices the member has not read. The first number comes with the
/// workspace, later ones with the live events, so the bell asks for nothing.
final unreadProvider = AsyncNotifierProvider.autoDispose
    .family<UnreadNotifier, int, int>(UnreadNotifier.new);

class UnreadNotifier extends AsyncNotifier<int> {
  UnreadNotifier(this.workspaceId);

  final int workspaceId;

  @override
  Future<int> build() {
    ref.watch(authUserIdProvider);
    return ref.cached(
      firstScreenOr(
        workspaceId,
        'unread',
        (home) => home.unread,
        () => client.notice.unreadCount(workspaceId),
      ),
    );
  }

  /// Adds [change] to the number, or asks again if it is on its way.
  void add([int change = 1]) {
    if (state.isLoading) return ref.invalidateSelf();
    state = AsyncData(max(0, (state.value ?? 0) + change));
  }

  void set(int count) => state = AsyncData(count);
}

typedef NoticePage = ({List<Notice> items, bool hasMore});

/// The member's notices, newest first, a page at a time.
final noticesProvider = AsyncNotifierProvider.autoDispose
    .family<NoticesNotifier, NoticePage, int>(NoticesNotifier.new);

class NoticesNotifier extends AsyncNotifier<NoticePage> {
  NoticesNotifier(this.workspaceId);

  /// The page size of the server.
  static const _pageSize = 30;

  final int workspaceId;
  var _loadingMore = false;

  Future<NoticePage> _fetch([int? beforeId]) async {
    final items = await client.notice.listNotices(
      workspaceId,
      beforeId: beforeId,
    );
    return (items: items, hasMore: items.length == _pageSize);
  }

  @override
  Future<NoticePage> build() {
    ref.watch(authUserIdProvider);
    return ref.cached(_fetch());
  }

  void _show(List<Notice> items) =>
      state = AsyncData((items: items, hasMore: state.value!.hasMore));

  /// One that just arrived.
  void add(Notice notice) {
    if (state.isLoading || _loadingMore) return ref.invalidateSelf();
    final page = state.value;
    if (page == null || page.items.any((n) => n.id == notice.id)) return;
    _show([notice, ...page.items]);
  }

  Future<void> loadMore() async {
    final page = state.value;
    if (page == null || !page.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await _fetch(page.items.last.id);
      if (!ref.mounted) return;
      state = AsyncData((
        items: [...page.items, ...next.items],
        hasMore: next.hasMore,
      ));
    } finally {
      _loadingMore = false;
    }
  }

  /// Shows it as read at once and tells the server in the background. If that
  /// fails the next load shows it unread again, which does no harm.
  void markRead(Notice notice) {
    if (notice.isRead) return;
    _mark(
      (n) => n.id == notice.id,
      client.notice.markRead(workspaceId, noticeId: notice.id),
    );
  }

  void markAllRead() {
    final newest = state.value?.items.firstOrNull?.id;
    if (newest == null) return;
    _mark((_) => true, client.notice.markRead(workspaceId, upToId: newest));
  }

  void _mark(bool Function(Notice) which, Future<int> saved) {
    final items = state.value!.items;
    final count = items.where((n) => !n.isRead && which(n)).length;
    _show([
      for (final n in items)
        !n.isRead && which(n) ? n.copyWith(isRead: true) : n,
    ]);
    final unread = ref.read(unreadProvider(workspaceId).notifier)..add(-count);
    unawaited(
      saved.then<void>(
        (left) {
          if (unread.ref.mounted) unread.set(left);
        },
        onError: (Object _) {
          if (ref.mounted) ref.invalidateSelf();
          if (unread.ref.mounted) unread.ref.invalidateSelf();
        },
      ),
    );
  }
}
