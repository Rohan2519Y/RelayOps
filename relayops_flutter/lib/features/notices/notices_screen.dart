// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../core/format.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/action_button.dart';
import '../../widgets/cards.dart';
import '../../widgets/max_width.dart';
import '../../widgets/motion.dart';
import '../../widgets/states.dart';
import '../live/live_provider.dart';
import 'notice_providers.dart';

/// What happened while the member was not looking, newest first.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key, required this.workspaceId});

  final int workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = noticesProvider(workspaceId);
    final page = ref.watch(provider);
    // Keeps the stream open, so new ones appear here too.
    ref.watch(liveProvider(workspaceId));
    final anyUnread = page.value?.items.any((n) => !n.isRead) ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.notifications),
        actions: [
          if (anyUnread)
            TextButton(
              onPressed: () => ref.read(provider.notifier).markAllRead(),
              child: const Text(Strings.markAllRead),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: MaxWidth(
        child: page.when(
          skipError: true,
          loading: () => const SkeletonList(count: 5),
          error: (error, _) => ErrorRetry(
            error: error,
            onRetry: () => ref.invalidate(provider),
          ),
          data: (page) => FadeIn(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(provider.future),
              child: page.items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        EmptyState(
                          icon: Icons.notifications_none,
                          title: Strings.noNotifications,
                          message: Strings.noNotificationsHint,
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      itemCount: page.items.length + (page.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, index) {
                        if (index == page.items.length) {
                          return ActionButton(
                            style: ActionStyle.text,
                            label: Strings.loadMore,
                            onPressed: () =>
                                ref.read(provider.notifier).loadMore(),
                          );
                        }
                        final notice = page.items[index];
                        return NoticeCard(
                          notice,
                          key: ValueKey(notice.id),
                          onTap: () {
                            ref.read(provider.notifier).markRead(notice);
                            // Someone who said "Me too" only hears about it.
                            if (!notice.canOpen) return;
                            // Pushed, so that going back returns here.
                            context.push(
                              Routes.incident(workspaceId, notice.incidentId),
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class NoticeCard extends StatelessWidget {
  const NoticeCard(this.notice, {super.key, required this.onTap});

  final Notice notice;
  final VoidCallback onTap;

  static (IconData, Color) _look(NoticeType type) => switch (type) {
    NoticeType.taskAssigned => (Icons.assignment_ind, AppColors.accentLight),
    NoticeType.taskTaken ||
    NoticeType.taskCancelled ||
    NoticeType.reportCancelled => (
      Icons.do_not_disturb_on_outlined,
      AppColors.textMuted,
    ),
    NoticeType.taskTimedOut => (Icons.timer_off_outlined, AppColors.high),
    NoticeType.reportAccepted => (Icons.directions_run, AppColors.medium),
    NoticeType.reportFixed => (Icons.build_circle_outlined, AppColors.low),
    NoticeType.workVerified ||
    NoticeType.reportVerified => (Icons.verified_outlined, AppColors.low),
    NoticeType.workRejected ||
    NoticeType.reportReopened => (Icons.replay, AppColors.high),
    NoticeType.criticalReport => (Icons.flag_rounded, AppColors.critical),
    NoticeType.needsAssignment => (Icons.person_search, AppColors.high),
    NoticeType.toVerify => (Icons.fact_check_outlined, AppColors.accentLight),
    NoticeType.overdue => (Icons.alarm, AppColors.critical),
    NoticeType.repeatProblem => (Icons.repeat_rounded, AppColors.high),
    NoticeType.comment => (Icons.chat_bubble_outline, AppColors.accentLight),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color) = _look(notice.type);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppColors.textMuted,
    );
    return Semantics(
      label: notice.isRead ? null : Strings.unread,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            IconBadge(icon, color: color, size: 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    Strings.noticeText(notice.type.name, notice.actorName),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: notice.isRead
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                  Text(
                    notice.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  if (notice.detail case final detail?)
                    Text(
                      notice.type == NoticeType.repeatProblem
                          ? detail
                          : '“$detail”',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  Text(formatAgo(notice.createdAt), style: muted),
                ],
              ),
            ),
            if (!notice.isRead)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xs),
                child: Icon(Icons.circle, size: 10, color: AppColors.accent),
              ),
          ],
        ),
      ),
    );
  }
}
