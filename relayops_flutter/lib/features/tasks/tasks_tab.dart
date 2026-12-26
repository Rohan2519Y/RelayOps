import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../widgets/motion.dart';
import '../../client.dart';
import '../../core/errors.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/due_label.dart';
import '../../widgets/pills.dart';
import '../../widgets/states.dart';
import '../incidents/incident_providers.dart';
import '../workspace/data_providers.dart';
import 'task_controls.dart';

/// A responder's home: whether they take work, and the work they have.
class TasksTab extends ConsumerStatefulWidget {
  const TasksTab(this.workspaceId, {super.key});

  final int workspaceId;

  @override
  ConsumerState<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends ConsumerState<TasksTab> {
  var _history = false;

  @override
  Widget build(BuildContext context) {
    final query = (workspaceId: widget.workspaceId, history: _history);
    final provider = myTasksProvider(query);
    final tasks = ref.watch(provider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(provider.future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          96,
        ),
        children: [
          _Availability(widget.workspaceId),
          const SizedBox(height: AppSpacing.lg),
          SegmentedButton(
            segments: const [
              ButtonSegment(value: false, label: Text(Strings.currentTasks)),
              ButtonSegment(value: true, label: Text(Strings.history)),
            ],
            selected: {_history},
            onSelectionChanged: (value) =>
                setState(() => _history = value.single),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...tasks.when(
            skipError: true,
            loading: () => const [SizedBox(height: 280, child: SkeletonList())],
            error: (error, _) => [
              ErrorRetry(
                error: error,
                onRetry: () => ref.invalidate(provider),
              ),
            ],
            data: (items) => [
              if (items.isEmpty)
                EmptyState(
                  icon: Icons.task_alt,
                  title: _history ? Strings.noHistory : Strings.noTasks,
                  message: _history ? null : Strings.noTasksHint,
                ),
              for (final item in items)
                Padding(
                  key: ValueKey(item.task.id),
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: FadeIn(child: _TaskCard(item)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatefulWidget {
  const _TaskCard(this.item);

  final TaskItem item;

  @override
  State<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<_TaskCard> {
  /// The report status the pill shows right after a tap, before the server
  /// has answered.
  IncidentStatus? _shown;

  @override
  void didUpdateWidget(_TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.incident.status != oldWidget.item.incident.status) {
      _shown = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final incident = item.incident;
    return AppCard(
      selected: item.task.status == TaskStatus.pending,
      onTap: () => context.go(
        Routes.incident(incident.workspaceId, incident.id!),
        extra: incident,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            incident.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(_shown ?? incident.status),
              PriorityPill(incident.priority),
              if (incident.zoneName case final zone?)
                Pill(
                  label: zone,
                  color: AppColors.textMuted,
                  icon: Icons.place_outlined,
                ),
              DueLabel(incident),
            ],
          ),
          TaskControls(
            item.task,
            onExpected: (next) => setState(() {
              _shown = switch (next) {
                TaskStatus.accepted => IncidentStatus.accepted,
                TaskStatus.inProgress => IncidentStatus.inProgress,
                TaskStatus.completed => IncidentStatus.resolved,
                _ => null,
              };
            }),
          ),
        ],
      ),
    );
  }
}

/// Availability and zone, which decide what gets assigned here.
class _Availability extends ConsumerStatefulWidget {
  const _Availability(this.workspaceId);

  final int workspaceId;

  @override
  ConsumerState<_Availability> createState() => _AvailabilityState();
}

class _AvailabilityState extends ConsumerState<_Availability> {
  /// The choice just tapped, shown before the server has confirmed it.
  Availability? _chosen;

  /// Tells the server in the background. The control already shows the choice,
  /// and a failure puts the old one back with the reason.
  void _save(Future<Object?> Function() action) {
    final container = ProviderScope.containerOf(context, listen: false);
    final id = widget.workspaceId;
    unawaited(() async {
      try {
        await action();
      } catch (error) {
        if (mounted) {
          setState(() => _chosen = null);
          showMessage(context, errorMessage(error));
        }
      }
      container.invalidate(myProfileProvider(id));
    }());
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.workspaceId;
    ref.listen(myProfileProvider(id), (_, next) {
      if (_chosen != null && next.value?.availability == _chosen) {
        setState(() => _chosen = null);
      }
    });
    final me = ref.watch(myProfileProvider(id)).value;
    final zones = ref.watch(zonesProvider(id)).value;
    if (me == null || zones == null) {
      return const SizedBox(height: 172, child: SkeletonList(count: 1));
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            Strings.availability,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SegmentedButton<Availability>(
            segments: [
              for (final value in Availability.values)
                ButtonSegment(
                  value: value,
                  label: Text(Strings.availabilities[value.name]!),
                ),
            ],
            selected: {_chosen ?? me.availability},
            showSelectedIcon: false,
            onSelectionChanged: (value) {
              setState(() => _chosen = value.single);
              _save(() => client.member.setMyAvailability(id, value.single));
            },
          ),
          DropdownButtonFormField<String?>(
            key: ValueKey(me.zone),
            initialValue: me.zone,
            dropdownColor: AppColors.surfaceHigh,
            decoration: const InputDecoration(labelText: Strings.myZone),
            items: [
              const DropdownMenuItem(child: Text(Strings.noZone)),
              for (final zone in zones)
                DropdownMenuItem(value: zone, child: Text(zone)),
            ],
            onChanged: (value) =>
                _save(() => client.member.setMyZone(id, value)),
          ),
        ],
      ),
    );
  }
}
