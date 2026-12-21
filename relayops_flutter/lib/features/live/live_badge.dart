// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/pills.dart';
import 'live_provider.dart';

/// "Live" or "Reconnecting…". Watching it also keeps the stream open.
class LiveBadge extends ConsumerWidget {
  const LiveBadge(this.workspaceId, {super.key});

  final int workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveProvider(workspaceId));
    return Pill(
      label: live ? Strings.live : Strings.reconnecting,
      color: live ? AppColors.low : AppColors.medium,
      icon: live ? Icons.circle : Icons.sync,
    );
  }
}
