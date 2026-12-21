// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relayops_client/relayops_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../widgets/action_button.dart';
import '../../client.dart';
import '../../core/errors.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/pills.dart';
import '../../widgets/states.dart';
import '../workspace/data_providers.dart';

class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab(this.summary, {super.key});

  final WorkspaceSummary summary;

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  final _name = TextEditingController();
  var _filled = false;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final id = widget.summary.workspaceId;
    try {
      await client.member.setMyName(id, _name.text);
      if (!mounted) return;
      ref.invalidate(myProfileProvider(id));
      showMessage(context, Strings.nameSaved);
    } catch (error) {
      if (mounted) showMessage(context, errorMessage(error));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _resetDemo() async {
    final id = widget.summary.workspaceId;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.resetDemoTitle),
        content: const Text(Strings.resetDemoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(Strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(Strings.resetAction),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await client.admin.resetDemo(id);
      if (!mounted) return;
      showMessage(context, Strings.resetDemoDone);
    } catch (error) {
      if (mounted) showMessage(context, errorMessage(error));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = widget.summary;
    final isDemo =
        summary.role == MemberRole.admin &&
        (ref.watch(isDemoProvider(summary.workspaceId)).value ?? false);
    final me = ref.watch(myProfileProvider(summary.workspaceId)).value;
    if (me != null && !_filled) {
      _name.text = me.displayName;
      _filled = true;
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        AppCard(
          child: Row(
            children: [
              IconBadge(templateIcon(summary.templateKey)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(summary.name, style: theme.textTheme.titleMedium),
                    Text(
                      Strings.templates[summary.templateKey]?.name ??
                          summary.templateKey,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              RolePill(summary.role),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _name,
          enabled: _filled,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: Strings.name),
        ),
        SubmitButton(label: Strings.save, busy: _busy, onPressed: _save),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: () => context.go(Routes.workspaces),
          icon: const Icon(Icons.swap_horiz),
          label: const Text(Strings.switchWorkspace),
        ),
        if (isDemo) ...[
          const SizedBox(height: AppSpacing.md),
          ActionButton(
            style: ActionStyle.outlined,
            icon: Icons.restart_alt,
            label: Strings.resetDemo,
            onPressed: _busy ? null : _resetDemo,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        ActionButton(
          style: ActionStyle.outlined,
          icon: Icons.logout,
          label: Strings.signOut,
          onPressed: () => client.auth.signOutDevice(),
        ),
      ],
    );
  }
}
