import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../widgets/action_button.dart';
import '../../client.dart';
import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/states.dart';
import '../incidents/incident_providers.dart';
import '../incidents/photos.dart';
import '../workspace/data_providers.dart';

/// The time left to accept. Only this text rebuilds each second.
class Countdown extends StatefulWidget {
  const Countdown(this.deadline, {super.key});

  final DateTime deadline;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.deadline.difference(DateTime.now());
    return Text(
      left.isNegative
          ? Strings.timeUp
          : Strings.acceptWithin(formatCountdown(left)),
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: left.inSeconds < 60 ? AppColors.critical : AppColors.medium,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// The buttons a responder has for one of their own tasks.
class TaskControls extends ConsumerStatefulWidget {
  const TaskControls(
    this.task, {
    super.key,
    this.onIncident = false,
    this.onExpected,
  });

  /// Told the status the buttons now show, or null when it was taken back.
  final ValueChanged<TaskStatus?>? onExpected;

  final Task task;

  /// On the incident screen rather than in the task list.
  final bool onIncident;

  @override
  ConsumerState<TaskControls> createState() => _TaskControlsState();
}

class _TaskControlsState extends ConsumerState<TaskControls> {
  /// Photos are on their way. This is the only wait the buttons show.
  var _uploading = false;

  /// What the buttons show right after a tap, before the server has answered.
  /// It is dropped as soon as the real task has moved on, or if the call fails.
  TaskStatus? _expected;
  TaskStatus? _from;
  var _proofAdded = 0;
  var _proofBase = 0;

  Task get _task {
    var task = widget.task;
    if (_expected != null) task = task.copyWith(status: _expected);
    if (_proofAdded > 0) {
      task = task.copyWith(
        proofPhotoUrls: [
          ...task.proofPhotoUrls,
          for (var i = 0; i < _proofAdded; i++) '',
        ],
      );
    }
    return task;
  }

  @override
  void didUpdateWidget(TaskControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_expected != null && widget.task.status != _from) {
      _expected = null;
      _from = null;
    }
    if (_proofAdded > 0 && widget.task.proofPhotoUrls.length > _proofBase) {
      _proofAdded = 0;
    }
  }

  /// Shows [next] at once and tells the server in the background. A failure
  /// puts the old buttons back with the reason.
  Future<void> _act(
    Future<void> Function() action,
    TaskStatus next,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final task = widget.task;
    setState(() {
      _from = task.status;
      _expected = next;
    });
    widget.onExpected?.call(next);
    HapticFeedback.mediumImpact();
    unawaited(() async {
      try {
        await action();
      } catch (error) {
        if (mounted) {
          widget.onExpected?.call(null);
          setState(() {
            _expected = null;
            _from = null;
          });
          showMessage(context, errorMessage(error));
        }
      }
      _refresh(container, task);
    }());
  }

  /// Reloads what shows this task. Nothing waits for it.
  static void _refresh(ProviderContainer container, Task task) {
    container
      ..invalidate(myTasksProvider)
      ..invalidate(incidentListProvider)
      ..invalidate(dashboardProvider(task.workspaceId))
      ..invalidate(
        incidentProvider((
          workspaceId: task.workspaceId,
          incidentId: task.incidentId,
        )),
      );
  }

  Future<void> _decline() async {
    final reason = await askText(
      context,
      title: Strings.declineTitle,
      label: Strings.declineReason,
      confirm: Strings.decline,
      minLength: 0,
    );
    if (reason == null || !mounted) return;
    await _act(
      () => client.task.declineTask(_task.workspaceId, _task.id!, reason),
      TaskStatus.declined,
    );
  }

  Future<void> _addProof() async {
    final picked = await pickPhotos(
      context,
      limit: 5 - _task.proofPhotoUrls.length,
    );
    if (picked.isEmpty || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final task = widget.task;
    setState(() => _uploading = true);
    try {
      // All photos travel at the same time.
      await Future.wait([
        for (final photo in picked)
          uploadPhoto(task.workspaceId, task.incidentId, photo, proof: true),
      ]);
      HapticFeedback.mediumImpact();
      if (mounted) {
        // Resolve can be used at once; the real count follows.
        _proofBase = task.proofPhotoUrls.length;
        setState(() => _proofAdded = picked.length);
      }
    } catch (error) {
      if (mounted) showMessage(context, errorMessage(error));
    }
    _refresh(container, task);
    if (mounted) setState(() => _uploading = false);
  }

  Future<void> _resolve() async {
    final note = await askText(
      context,
      title: Strings.resolve,
      label: Strings.resolutionNote,
      confirm: Strings.resolve,
    );
    if (note == null || !mounted) return;
    await _act(
      () => client.task.resolveTask(_task.workspaceId, _task.id!, note),
      TaskStatus.completed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ws = _task.workspaceId;
    final id = _task.id!;
    Future<void> Function()? when(Future<void> Function() action) =>
        _uploading ? null : action;
    final buttons = switch (_task.status) {
      TaskStatus.pending => [
        Countdown(_task.acceptDeadline),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: ActionButton(
                style: ActionStyle.outlined,
                label: Strings.decline,
                onPressed: when(_decline),
              ),
            ),
            Expanded(
              child: ActionButton(
                label: Strings.accept,
                onPressed: when(
                  () => _act(
                    () => client.task.acceptTask(ws, id),
                    TaskStatus.accepted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
      TaskStatus.accepted => [
        ActionButton(
          icon: Icons.play_arrow,
          label: Strings.startWork,
          onPressed: when(
            () => _act(
              () => client.task.startTask(ws, id),
              TaskStatus.inProgress,
            ),
          ),
        ),
      ],
      TaskStatus.inProgress => [
        if (_task.proofPhotoUrls.length < 5)
          ActionButton(
            style: ActionStyle.outlined,
            icon: Icons.add_a_photo_outlined,
            label: _task.proofPhotoUrls.isEmpty
                ? Strings.addProof
                : '${Strings.addProof} (${_task.proofPhotoUrls.length})',
            onPressed: when(_addProof),
          ),
        ActionButton(
          icon: Icons.check,
          label: Strings.resolve,
          onPressed: _task.proofPhotoUrls.isEmpty ? null : when(_resolve),
        ),
      ],
      _ => const <Widget>[],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: buttons,
    );
  }
}
