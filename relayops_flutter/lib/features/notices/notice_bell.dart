// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import 'notice_providers.dart';

/// Opens the notifications. The number of unread ones changes live.
class NoticeBell extends ConsumerWidget {
  const NoticeBell(this.workspaceId, {super.key});

  final int workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadProvider(workspaceId)).value ?? 0;
    return IconButton(
      tooltip: unread == 0
          ? Strings.notifications
          : Strings.unreadNotifications(unread),
      onPressed: () => context.go(Routes.notifications(workspaceId)),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        backgroundColor: AppColors.critical,
        // White on this red is too faint to read at this size.
        textColor: AppColors.background,
        child: Icon(
          unread > 0 ? Icons.notifications : Icons.notifications_none,
        ),
      ),
    );
  }
}
