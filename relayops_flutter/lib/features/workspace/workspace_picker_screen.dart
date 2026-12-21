// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relayops_client/relayops_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/pills.dart';
import '../../widgets/max_width.dart';
import '../../widgets/states.dart';
import 'workspace_providers.dart';

class WorkspacePickerScreen extends ConsumerWidget {
  const WorkspacePickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaces = ref.watch(myWorkspacesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.workspaces),
        actions: [
          IconButton(
            tooltip: Strings.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => client.auth.signOutDevice(),
          ),
        ],
      ),
      body: MaxWidth(
        child: workspaces.when(
          loading: () => const SkeletonList(),
          error: (error, _) => ErrorRetry(
            error: error,
            onRetry: () => ref.invalidate(myWorkspacesProvider),
          ),
          data: (items) => RefreshIndicator(
            onRefresh: () => ref.refresh(myWorkspacesProvider.future),
            child: items.isEmpty
                ? ListView(
                    children: const [
                      EmptyState(
                        icon: Icons.groups_outlined,
                        title: Strings.noWorkspaces,
                        message: Strings.noWorkspacesHint,
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, index) => _WorkspaceCard(items[index]),
                  ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: MaxWidth(
          shrinkHeight: true,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.icon(
                  onPressed: () => context.go(Routes.create),
                  icon: const Icon(Icons.add),
                  label: const Text(Strings.createWorkspace),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.go(Routes.join),
                  icon: const Icon(Icons.vpn_key_outlined),
                  label: const Text(Strings.joinWorkspace),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkspaceCard extends StatelessWidget {
  const _WorkspaceCard(this.workspace);

  final WorkspaceSummary workspace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: () => context.go(Routes.workspace(workspace.workspaceId)),
      child: Row(
        children: [
          IconBadge(templateIcon(workspace.templateKey)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workspace.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  Strings.templates[workspace.templateKey]?.name ??
                      workspace.templateKey,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          RolePill(workspace.role),
        ],
      ),
    );
  }
}
