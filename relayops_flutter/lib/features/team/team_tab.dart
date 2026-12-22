import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../widgets/motion.dart';
import '../../widgets/action_button.dart';
import '../../client.dart';
import '../../core/errors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/pills.dart';
import '../../widgets/states.dart';
import '../incidents/incident_providers.dart';
import '../workspace/data_providers.dart';
import '../workspace/workspace_providers.dart';

/// Members, their roles and skills, and the invite code.
class TeamTab extends ConsumerWidget {
  const TeamTab(this.summary, {super.key});

  final WorkspaceSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final provider = membersProvider(summary.workspaceId);
    return ref
        .watch(provider)
        .when(
          skipError: true,
          loading: () => const SkeletonList(),
          error: (error, _) => ErrorRetry(
            error: error,
            onRetry: () => ref.invalidate(provider),
          ),
          data: (members) => FadeIn(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(provider.future),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: members.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  if (index == 0) return _InviteCode(summary);
                  final member = members[index - 1];
                  return AppCard(
                    onTap: () => showAppSheet<void>(
                      context,
                      title: member.displayName,
                      builder: (_) => _MemberForm(summary.workspaceId, member),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                member.memberId == summary.memberId
                                    ? '${member.displayName} (${Strings.you})'
                                    : member.displayName,
                                style: theme.textTheme.titleMedium,
                              ),
                              if (member.role == MemberRole.responder)
                                Text(
                                  [
                                    Strings.availabilities[member
                                        .availability
                                        .name]!,
                                    ?member.zone,
                                    Strings.activeTasks(member.activeTaskCount),
                                    if (member.skills.isNotEmpty)
                                      member.skills
                                          .map(Strings.keyLabel)
                                          .join(', '),
                                  ].join(' · '),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        RolePill(member.role),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
  }
}

class _InviteCode extends ConsumerWidget {
  const _InviteCode(this.summary);

  final WorkspaceSummary summary;

  Future<void> _replace(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.newCodeTitle),
        content: const Text(Strings.newCodeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(Strings.replace),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await client.workspace.regenerateInviteCode(summary.workspaceId);
      if (context.mounted) {
        ref.invalidate(workspaceProvider(summary.workspaceId));
        await ref.read(workspaceProvider(summary.workspaceId).future);
      }
    } catch (error) {
      if (context.mounted) showMessage(context, errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final code = summary.inviteCode;
    if (code == null) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Strings.inviteCode, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          SelectableText(
            code,
            style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: 4),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) {
                    showMessage(context, Strings.codeCopied);
                  }
                },
                icon: const Icon(Icons.copy),
                label: const Text(Strings.copyCode),
              ),
              ActionButton(
                style: ActionStyle.text,
                icon: Icons.refresh,
                label: Strings.newCode,
                onPressed: () => _replace(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Role, skills and zone of one member. Each change is saved at once.
class _MemberForm extends ConsumerStatefulWidget {
  const _MemberForm(this.workspaceId, this.member);

  final int workspaceId;
  final MemberInfo member;

  @override
  ConsumerState<_MemberForm> createState() => _MemberFormState();
}

class _MemberFormState extends ConsumerState<_MemberForm> {
  late var _member = widget.member;
  String? _error;

  /// Shows [change] at once and saves in the background. A failed save puts
  /// the old values back.
  void _save(
    MemberInfo Function(MemberInfo) change,
    Future<MemberInfo> Function() action,
  ) {
    final before = _member;
    final container = ProviderScope.containerOf(context, listen: false);
    final ws = widget.workspaceId;
    setState(() {
      _member = change(before);
      _error = null;
    });
    unawaited(() async {
      try {
        await action();
        container.invalidate(membersProvider(ws));
        container.invalidate(workspaceProvider(ws));
      } catch (error) {
        if (!mounted) return;
        // A snackbar would be hidden behind the sheet.
        setState(() {
          _member = before;
          _error = errorMessage(error);
        });
      }
    }());
  }

  @override
  Widget build(BuildContext context) {
    final ws = widget.workspaceId;
    final id = _member.memberId;
    final metadata = ref.watch(metadataProvider(ws)).value;
    final zones = ref.watch(zonesProvider(ws)).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        SegmentedButton<MemberRole>(
          segments: [
            for (final role in MemberRole.values)
              ButtonSegment(
                value: role,
                label: Text(Strings.roles[role.name]!),
              ),
          ],
          selected: {_member.role},
          showSelectedIcon: false,
          onSelectionChanged: (value) => _save(
            (m) => m.copyWith(role: value.single),
            () => client.member.updateMemberRole(ws, id, value.single),
          ),
        ),
        if (_member.role == MemberRole.responder &&
            metadata != null &&
            zones != null) ...[
          Text(Strings.skills, style: Theme.of(context).textTheme.labelLarge),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final skill in metadata.skills)
                FilterChip(
                  label: Text(Strings.keyLabel(skill.key)),
                  selected: _member.skills.contains(skill.key),
                  onSelected: (on) {
                    final skills = [
                      ..._member.skills.where((s) => s != skill.key),
                      if (on) skill.key,
                    ];
                    _save(
                      (m) => m.copyWith(skills: skills),
                      () => client.member.updateMemberSkills(ws, id, skills),
                    );
                  },
                ),
            ],
          ),
          DropdownButtonFormField<String?>(
            key: ValueKey(_member.zone),
            initialValue: _member.zone,
            dropdownColor: AppColors.surface,
            decoration: const InputDecoration(labelText: Strings.zone),
            items: [
              const DropdownMenuItem(child: Text(Strings.noZone)),
              for (final zone in zones)
                DropdownMenuItem(value: zone, child: Text(zone)),
            ],
            onChanged: (zone) => _save(
              (m) => m.copyWith(zone: zone),
              () => client.member.updateMemberZone(ws, id, zone),
            ),
          ),
        ],
        if (_error case final error?)
          Text(error, style: const TextStyle(color: AppColors.critical)),
      ],
    );
  }
}
