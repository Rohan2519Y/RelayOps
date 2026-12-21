// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../widgets/motion.dart';
import '../../core/format.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../incidents/incident_list.dart';
import 'board_view.dart';
import '../incidents/incident_search_bar.dart';
import '../incidents/incident_providers.dart';
import '../workspace/data_providers.dart';

/// The admin's live view: counters, filters and the incident feed.
class DashboardTab extends ConsumerStatefulWidget {
  const DashboardTab(this.workspaceId, {super.key});

  final int workspaceId;

  @override
  ConsumerState<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends ConsumerState<DashboardTab> {
  late IncidentQuery _query = allIncidents(widget.workspaceId);
  var _board = false;

  void _filter({
    IncidentStatus? Function()? status,
    Priority? Function()? priority,
    String? Function()? zone,
    String? Function()? category,
    bool? attention,
    String? search,
    bool? oldest,
  }) => setState(() {
    _query = (
      workspaceId: widget.workspaceId,
      status: status == null ? _query.status : status(),
      priority: priority == null ? _query.priority : priority(),
      zone: zone == null ? _query.zone : zone(),
      category: category == null ? _query.category : category(),
      attention: attention ?? _query.attention,
      search: search ?? _query.search,
      oldest: oldest ?? _query.oldest,
    );
  });

  @override
  Widget build(BuildContext context) {
    final id = widget.workspaceId;
    final metadata = ref.watch(metadataProvider(id)).value;
    return RefreshIndicator(
      onRefresh: () {
        ref.invalidate(dashboardProvider(id));
        return ref.refresh(incidentListProvider(_query).future);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverToBoxAdapter(child: _Counters(id)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.view_agenda_outlined),
                    label: Text(Strings.listView),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.view_column_outlined),
                    label: Text(Strings.boardView),
                  ),
                ],
                selected: {_board},
                onSelectionChanged: (value) =>
                    setState(() => _board = value.single),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: IncidentSearchBar(
              search: _query.search,
              oldest: _query.oldest,
              onChanged: (search, oldest) =>
                  _filter(search: search, oldest: oldest),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  FilterChip(
                    label: const Text(Strings.needsAttention),
                    selected: _query.attention,
                    onSelected: (value) => _filter(attention: value),
                  ),
                  _Filter<IncidentStatus>(
                    label: Strings.status,
                    value: _query.status,
                    options: {
                      for (final s in IncidentStatus.values)
                        s: Strings.statuses[s.name]!,
                    },
                    onChanged: (v) => _filter(status: () => v),
                  ),
                  _Filter<Priority>(
                    label: Strings.priority,
                    value: _query.priority,
                    options: {
                      for (final p in Priority.values)
                        p: Strings.priorities[p.name]!,
                    },
                    onChanged: (v) => _filter(priority: () => v),
                  ),
                  if (metadata != null) ...[
                    _Filter<String>(
                      label: Strings.zone,
                      value: _query.zone,
                      options: {for (final z in metadata.zones) z: z},
                      onChanged: (v) => _filter(zone: () => v),
                    ),
                    _Filter<String>(
                      label: Strings.category,
                      value: _query.category,
                      options: {
                        for (final c in metadata.categories) c.key: c.label,
                      },
                      onChanged: (v) => _filter(category: () => v),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          if (_board)
            // The board shows every status as a column, so one status filter
            // would leave it with a single column.
            SliverToBoxAdapter(
              child: BoardView((
                workspaceId: _query.workspaceId,
                status: null,
                priority: _query.priority,
                zone: _query.zone,
                category: _query.category,
                attention: _query.attention,
                search: _query.search,
                oldest: _query.oldest,
              )),
            )
          else
            ...incidentSlivers(
              context,
              ref,
              _query,
              emptyTitle: _query == allIncidents(id)
                  ? Strings.noReports
                  : Strings.noMatches,
            ),
        ],
      ),
    );
  }
}

/// A chip that opens a menu of choices, with "All" to clear it.
class _Filter<T> extends StatelessWidget {
  const _Filter({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        onPressed: () => onChanged(null),
        child: const Text(Strings.all),
      ),
      for (final MapEntry(:key, value: text) in options.entries)
        MenuItemButton(onPressed: () => onChanged(key), child: Text(text)),
    ],
    builder: (context, menu, _) => FilterChip(
      label: Text(options[value] ?? label),
      selected: value != null,
      onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
    ),
  );
}

class _Counters extends ConsumerWidget {
  const _Counters(this.workspaceId);

  final int workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardProvider(workspaceId)).value;
    String time(int? seconds) =>
        seconds == null ? Strings.noValue : formatDuration(seconds);
    final counters = [
      (Strings.openCount, _count(summary?.open), AppColors.accentLight),
      (Strings.criticalCount, _count(summary?.critical), AppColors.critical),
      (
        Strings.unassignedCount,
        _count(summary?.needsAssignment),
        AppColors.high,
      ),
      (Strings.toVerifyCount, _count(summary?.toVerify), AppColors.low),
      (
        Strings.averageAssign,
        _text(time(summary?.averageAssignSeconds)),
        AppColors.text,
      ),
      (
        Strings.averageResolve,
        _text(time(summary?.averageResolveSeconds)),
        AppColors.text,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 560 ? 6 : 3;
        final width =
            (constraints.maxWidth - (columns - 1) * AppSpacing.sm) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (label, value, color) in counters)
              SizedBox(width: width, child: _Counter(label, value, color)),
          ],
        );
      },
    );
  }
}

/// A number that counts to its new value. Empty until it is known.
_Value _count(int? number) =>
    (style) => number == null
    ? Text('', style: style)
    : TweenAnimationBuilder(
        tween: IntTween(begin: 0, end: number),
        duration: motion * 2,
        builder: (_, shown, _) => Text('$shown', style: style),
      );

_Value _text(String value) =>
    (style) => Text(value, maxLines: 1, style: style);

typedef _Value = Widget Function(TextStyle? style);

class _Counter extends StatelessWidget {
  const _Counter(this.label, this.value, this.color);

  final String label;
  final _Value value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: MergeSemantics(
        child: Column(
          children: [
            value(theme.textTheme.titleLarge?.copyWith(color: color)),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
