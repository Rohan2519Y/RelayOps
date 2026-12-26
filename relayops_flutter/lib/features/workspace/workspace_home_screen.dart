// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../widgets/motion.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/states.dart';
import '../analytics/analytics_tab.dart';
import '../dashboard/dashboard_tab.dart';
import '../incidents/incident_list.dart';
import '../incidents/incident_providers.dart';
import '../incidents/incident_search_bar.dart';
import '../live/live_badge.dart';
import '../live/offline_banner.dart';
import '../notices/notice_bell.dart';
import '../notices/notice_providers.dart';
import 'data_providers.dart';
import '../profile/profile_tab.dart';
import '../tasks/tasks_tab.dart';
import '../team/team_tab.dart';
import 'workspace_providers.dart';

class WorkspaceHomeScreen extends ConsumerWidget {
  const WorkspaceHomeScreen({super.key, required this.workspaceId});

  final int workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = workspaceProvider(workspaceId);
    final workspace = ref.watch(provider);
    return workspace.when(
      skipError: true,
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const SkeletonList(count: 2),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorRetry(
          error: error,
          onRetry: () => ref.invalidate(provider),
        ),
      ),
      // A new role means different tabs.
      data: (summary) => _Shell(summary, key: ValueKey(summary.role)),
    );
  }
}

typedef _Tab = ({String label, IconData icon, Widget body});

/// The tabs for the signed-in member's role.
class _Shell extends ConsumerStatefulWidget {
  const _Shell(this.summary, {super.key});

  final WorkspaceSummary summary;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell>
    with SingleTickerProviderStateMixin {
  var _selected = 0;

  late final _fade = AnimationController(
    vsync: this,
    duration: motion,
    value: 1,
  );

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  /// Tabs are built on first visit, then kept.
  final _visited = <int>{0};

  List<_Tab> _tabs() {
    final summary = widget.summary;
    final id = summary.workspaceId;
    final reports = (
      label: Strings.reports,
      icon: Icons.assignment_outlined,
      body: _Reports(id),
    );
    return [
      ...switch (summary.role) {
        MemberRole.admin => [
          (
            label: Strings.dashboard,
            icon: Icons.space_dashboard_outlined,
            body: DashboardTab(id),
          ),
          (
            label: Strings.analytics,
            icon: Icons.insights_outlined,
            body: AnalyticsTab(id),
          ),
          (
            label: Strings.team,
            icon: Icons.groups_outlined,
            body: TeamTab(summary),
          ),
        ],
        MemberRole.responder => [
          (label: Strings.tasks, icon: Icons.task_alt, body: TasksTab(id)),
          reports,
        ],
        MemberRole.reporter => [reports],
      },
      (
        label: Strings.profile,
        icon: Icons.person_outline,
        body: ProfileTab(summary),
      ),
    ];
  }

  void _select(int index) {
    if (index == _selected) return;
    setState(() {
      _selected = index;
      _visited.add(index);
    });
    _fade.forward(from: 0);
  }

  /// Reads everything again. Pull to refresh does not work with a mouse.
  void _refreshAll() {
    final id = widget.summary.workspaceId;
    ref.invalidate(incidentListProvider);
    ref.invalidate(myTasksProvider);
    ref.invalidate(dashboardProvider(id));
    ref.invalidate(membersProvider(id));
    ref.invalidate(analyticsProvider(id));
    ref.invalidate(unreadProvider(id));
    ref.invalidate(noticesProvider(id));
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs();
    final id = widget.summary.workspaceId;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    // Not where it would only cover the content.
    final canReport = !const {
      Strings.analytics,
      Strings.profile,
    }.contains(tabs[_selected].label);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(widget.summary.name),
        actions: [
          NoticeBell(id),
          IconButton(
            tooltip: Strings.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAll,
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.sm,
              right: AppSpacing.lg,
            ),
            child: LiveBadge(id),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide) ...[
            NavigationRail(
              selectedIndex: _selected,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final tab in tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.icon),
                    label: Text(tab.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(
            child: Column(
              children: [
                OfflineBanner(id),
                Expanded(
                  child: Center(
                    // Keeps lines readable on tablets and desktops.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide ? 1100 : 720),
                      child: FadeTransition(
                        opacity: _fade,
                        child: IndexedStack(
                          index: _selected,
                          children: [
                            for (final (index, tab) in tabs.indexed)
                              _visited.contains(index)
                                  ? tab.body
                                  : const SizedBox.shrink(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: canReport
          ? FloatingActionButton.extended(
              onPressed: () => context.go(Routes.report(id)),
              icon: const Icon(Icons.add_alert_outlined),
              label: const Text(Strings.reportIssue),
            )
          : null,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selected,
              onDestinationSelected: _select,
              destinations: [
                for (final tab in tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    label: tab.label,
                  ),
              ],
            ),
    );
  }
}

/// The incidents a reporter or responder may see.
class _Reports extends ConsumerStatefulWidget {
  const _Reports(this.workspaceId);

  final int workspaceId;

  @override
  ConsumerState<_Reports> createState() => _ReportsState();
}

class _ReportsState extends ConsumerState<_Reports> {
  late IncidentQuery _query = allIncidents(widget.workspaceId);

  @override
  Widget build(BuildContext context) {
    final query = _query;
    return RefreshIndicator(
      onRefresh: () => ref.refresh(incidentListProvider(query).future),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverToBoxAdapter(
              child: Text(
                Strings.myReports,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: IncidentSearchBar(
              search: query.search,
              oldest: query.oldest,
              onChanged: (search, oldest) => setState(
                () => _query = (
                  workspaceId: query.workspaceId,
                  status: query.status,
                  priority: query.priority,
                  zone: query.zone,
                  category: query.category,
                  attention: query.attention,
                  overdue: query.overdue,
                  search: search,
                  oldest: oldest,
                ),
              ),
            ),
          ),
          ...incidentSlivers(
            context,
            ref,
            query,
            emptyTitle: query == allIncidents(widget.workspaceId)
                ? Strings.noReports
                : Strings.noMatches,
            emptyMessage: query == allIncidents(widget.workspaceId)
                ? Strings.noReportsHint
                : null,
          ),
        ],
      ),
    );
  }
}
