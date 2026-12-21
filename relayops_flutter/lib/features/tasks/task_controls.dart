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
  const TaskControls(this.task, {super.key, this.onIncident = false});

  final Task task;

  /// On the incident screen rather than in the task list.
  final bool onIncident;

  @override
  ConsumerState<TaskControls> createState() => _TaskControlsState();
}

class _TaskControlsState extends ConsumerState<TaskControls> {
  var _busy = false;

  Task get _task => widget.task;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      HapticFeedback.mediumImpact();
    } catch (error) {
      if (mounted) showMessage(context, errorMessage(error));
    }
    if (!mounted) return;
    final detail = incidentProvider((
      workspaceId: _task.workspaceId,
      incidentId: _task.incidentId,
    ));
    final current = myTasksProvider((
      workspaceId: _task.workspaceId,
      history: false,
    ));
    ref.invalidate(myTasksProvider);
    ref.invalidate(incidentListProvider);
    ref.invalidate(detail);
    // Stay busy until the screen shows the change.
    try {
      await ref.read(widget.onIncident ? detail.future : current.future);
    } catch (_) {
      // The screen keeps what it had; pull to refresh tries again.
    }
    if (mounted) setState(() => _busy = false);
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
    await _run(
      () => client.task.declineTask(_task.workspaceId, _task.id!, reason),
    );
  }

  Future<void> _addProof() async {
    final picked = await pickPhotos(
      context,
      limit: 5 - _task.proofPhotoUrls.length,
    );
    if (picked.isEmpty || !mounted) return;
    await _run(() async {
      for (final photo in picked) {
        await uploadPhoto(
          _task.workspaceId,
          _task.incidentId,
          photo,
          proof: true,
        );
      }
    });
  }

  Future<void> _resolve() async {
    final note = await askText(
      context,
      title: Strings.resolve,
      label: Strings.resolutionNote,
      confirm: Strings.resolve,
    );
    if (note == null || !mounted) return;
    await _run(
      () => client.task.resolveTask(_task.workspaceId, _task.id!, note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ws = _task.workspaceId;
    final id = _task.id!;
    Future<void> Function()? when(Future<void> Function() action) =>
        _busy ? null : action;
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
                  () => _run(() => client.task.acceptTask(ws, id)),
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
          onPressed: when(() => _run(() => client.task.startTask(ws, id))),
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
