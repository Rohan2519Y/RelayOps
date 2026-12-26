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
import '../../widgets/due_label.dart';
import '../../widgets/pills.dart';
import '../../widgets/states.dart';
import '../incidents/incident_providers.dart';

/// The same reports as the list, laid out as columns by progress. Updates live
/// like the list, because it reads the same provider.
class BoardView extends ConsumerWidget {
  const BoardView(this.query, {super.key});

  final IncidentQuery query;

  /// How many reports the board loads before it stops asking for more.
  static const _limit = 150;

  static const _columns = <_Column>[
    _Column('triaged', {IncidentStatus.reported, IncidentStatus.triaged}),
    _Column('assigned', {IncidentStatus.assigned, IncidentStatus.accepted}),
    _Column('inProgress', {IncidentStatus.inProgress}),
    _Column('resolved', {IncidentStatus.resolved}),
    _Column('verified', {IncidentStatus.verified}),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = incidentListProvider(query);
    final page = ref.watch(provider);
    return page.when(
      skipError: true,
      loading: () => const SizedBox(height: 280, child: SkeletonList()),
      error: (error, _) =>
          ErrorRetry(error: error, onRetry: () => ref.invalidate(provider)),
      data: (data) {
        if (data.hasMore && data.items.length < _limit) {
          // The board needs everything, so it asks for the next page itself.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) ref.read(provider.notifier).loadMore();
          });
        }
        // Merged repeats stay with their original, like the open counter.
        final items = [
          for (final i in data.items)
            if (i.duplicateOfId == null) i,
        ];
        final height = (MediaQuery.sizeOf(context).height * 0.62).clamp(
          420.0,
          760.0,
        );
        return Column(
          children: [
            SizedBox(
              height: height,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = AppSpacing.md;
                  const pad = AppSpacing.lg;
                  final wide = constraints.maxWidth >= 1000;
                  final width = wide
                      ? (constraints.maxWidth -
                                2 * pad -
                                (_columns.length - 1) * gap) /
                            _columns.length
                      : 280.0;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: pad),
                    itemCount: _columns.length,
                    separatorBuilder: (_, _) => const SizedBox(width: gap),
                    itemBuilder: (_, index) => SizedBox(
                      width: width,
                      child: _ColumnView(
                        _columns[index],
                        [
                          for (final i in items)
                            if (_columns[index].statuses.contains(i.status)) i,
                        ],
                        workspaceId: query.workspaceId,
                      ),
                    ),
                  );
                },
              ),
            ),
            if (data.hasMore && data.items.length >= _limit)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  Strings.boardMore,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Column {
  const _Column(this.key, this.statuses);

  final String key;
  final Set<IncidentStatus> statuses;
}

class _ColumnView extends StatelessWidget {
  const _ColumnView(this.column, this.items, {required this.workspaceId});

  final _Column column;
  final List<Incident> items;
  final int workspaceId;

  Color get _color => switch (column.key) {
    'resolved' || 'verified' => AppColors.low,
    'inProgress' || 'assigned' => AppColors.medium,
    _ => AppColors.accentLight,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    Strings.boardColumns[column.key]!,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  '${items.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      Strings.boardEmpty,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      0,
                      AppSpacing.sm,
                      AppSpacing.sm,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) => _BoardCard(
                      items[index],
                      onTap: () => context.go(
                        Routes.incident(workspaceId, items[index].id!),
                        extra: items[index],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BoardCard extends StatelessWidget {
  const _BoardCard(this.incident, {required this.onTap});

  final Incident incident;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.surfaceHigh,
      borderRadius: AppRadius.control,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                incident.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                [?incident.zoneName, formatTime(incident.createdAt)].join(
                  ' · ',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (incident.triageSource != null)
                    PriorityPill(incident.priority),
                  if (incident.needsManualAssignment &&
                      incident.status == IncidentStatus.triaged)
                    const Pill(
                      label: Strings.boardAssign,
                      color: AppColors.critical,
                    ),
                  if (incident.duplicateCount > 0)
                    Pill(
                      label: Strings.reportedAgain(incident.duplicateCount),
                      color: AppColors.accentLight,
                    ),
                  if (incident.supportCount > 0)
                    Pill(
                      icon: Icons.group_outlined,
                      label: Strings.alsoAffected(incident.supportCount),
                      color: AppColors.accentLight,
                    ),
                  DueLabel(incident),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
