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
import '../../core/format.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/due_label.dart';
import '../../widgets/pills.dart';
import '../../widgets/stars.dart';
import '../../widgets/states.dart';
import '../dashboard/admin_sheets.dart';
import '../live/live_badge.dart';
import '../tasks/task_controls.dart';
import '../workspace/data_providers.dart';
import 'incident_providers.dart';
import 'photos.dart';

class IncidentScreen extends ConsumerWidget {
  const IncidentScreen({
    super.key,
    required this.workspaceId,
    required this.incidentId,
    this.preview,
  });

  final int workspaceId;
  final int incidentId;
  final Incident? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (workspaceId: workspaceId, incidentId: incidentId);
    final provider = incidentProvider(key);
    final detail = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.incident),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: LiveBadge(workspaceId),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: detail.when(
            // A failed refresh keeps the report on screen, unless it is gone.
            skipError: !isGone(detail.error),
            loading: () => switch (preview) {
              final known? when known.id == incidentId => _Preview(known),
              _ => const SkeletonList(),
            },
            error: (error, _) => isGone(error)
                ? const EmptyState(
                    icon: Icons.search_off,
                    title: Strings.reportGone,
                    message: Strings.reportGoneHint,
                  )
                : ErrorRetry(
                    error: error,
                    onRetry: () => ref.invalidate(provider),
                  ),
            data: (detail) => FadeIn(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(provider.future),
                child: _Detail(incidentKey: key, detail: detail),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The top of the screen from what the list had, while the rest loads.
class _Preview extends StatelessWidget {
  const _Preview(this.incident);

  final Incident incident;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                StatusPill(incident.status),
                if (incident.triageSource != null)
                  PriorityPill(incident.priority),
              ],
            ),
            AppCard(
              child: Text(
                incident.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
      const Expanded(child: SkeletonList(count: 2)),
    ],
  );
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.incidentKey, required this.detail});

  final IncidentKey incidentKey;
  final IncidentDetail detail;

  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  var _busy = false;

  /// What the screen shows right after a tap, before the server has answered.
  /// It is dropped once the real incident has moved on, or if the call fails.
  IncidentDetail Function(IncidentDetail)? _patch;
  IncidentStatus? _from;

  /// Comments just sent, shown at once until the real timeline has them.
  final _comments = <TimelineEntry>[];
  var _timelineBase = 0;

  IncidentDetail get _detail {
    var detail = widget.detail;
    if (_patch != null) detail = _patch!(detail);
    if (_comments.isNotEmpty) {
      detail = detail.copyWith(timeline: [...detail.timeline, ..._comments]);
    }
    return detail;
  }

  @override
  void didUpdateWidget(_Detail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_patch != null && widget.detail.incident.status != _from) {
      _patch = null;
      _from = null;
    }
    if (_comments.isNotEmpty && widget.detail.timeline.length > _timelineBase) {
      _comments.clear();
    }
  }

  /// Runs a change. With a [patch] the screen shows the result at once and the
  /// server is told in the background; without one the button waits for the
  /// server. Either way the screens behind reload without anyone waiting.
  Future<void> _change(
    Future<void> Function() action, {
    IncidentDetail Function(IncidentDetail)? patch,
    String? failure,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final key = widget.incidentKey;
    if (patch != null) {
      setState(() {
        _from = widget.detail.incident.status;
        _patch = patch;
      });
      HapticFeedback.mediumImpact();
    } else {
      setState(() => _busy = true);
    }
    Future<void> run() async {
      try {
        await action();
      } catch (error) {
        if (mounted) {
          setState(() {
            _patch = null;
            _from = null;
          });
          // The server's own reason says more than a general message.
          showMessage(
            context,
            error is RelayException
                ? errorMessage(error)
                : failure ?? errorMessage(error),
          );
        }
      }
      container
        ..invalidate(incidentListProvider)
        ..invalidate(dashboardProvider(key.workspaceId))
        ..invalidate(incidentProvider(key));
      if (mounted) setState(() => _busy = false);
    }

    if (patch != null) {
      unawaited(run());
    } else {
      await run();
    }
  }

  /// The detail as it will be once [status] is reached.
  static IncidentDetail Function(IncidentDetail) _became(
    IncidentStatus status,
    String type,
    String message, {
    bool canReopen = false,
  }) =>
      (detail) => detail.copyWith(
        incident: detail.incident.copyWith(status: status),
        canReview: false,
        canCancel: false,
        canAssign: false,
        canEditTriage: false,
        canAddPhoto: false,
        canReopen: canReopen,
        timeline: [
          ...detail.timeline,
          TimelineEntry(
            eventType: type,
            message: message,
            createdAt: DateTime.now(),
          ),
        ],
      );

  Future<void> _addPhotos() async {
    final picked = await pickPhotos(
      context,
      limit: 3 - widget.detail.incident.photoUrls.length,
    );
    if (picked.isEmpty || !mounted) return;
    final key = widget.incidentKey;
    await _change(
      () => Future.wait([
        for (final photo in picked)
          uploadPhoto(key.workspaceId, key.incidentId, photo),
      ]),
      failure: Strings.photoRejected,
    );
  }

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.cancelTitle),
        content: const Text(Strings.cancelBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(Strings.keep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(Strings.cancelIncident),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final key = widget.incidentKey;
    await _change(
      () => client.incident.cancelIncident(key.workspaceId, key.incidentId),
      patch: _became(
        IncidentStatus.cancelled,
        'cancelled',
        'Cancelled',
        canReopen:
            widget.detail.canAssign ||
            widget.detail.canReview ||
            widget.detail.canEditTriage ||
            widget.detail.canReopen,
      ),
    );
  }

  Future<void> _reopen() async {
    final reason = await askText(
      context,
      title: Strings.reopenTitle,
      label: Strings.reopenReason,
      confirm: Strings.reopen,
    );
    if (reason == null || !mounted) return;
    final key = widget.incidentKey;
    await _change(
      () => client.admin.reopenIncident(
        key.workspaceId,
        key.incidentId,
        reason,
      ),
      patch: _became(
        IncidentStatus.triaged,
        'reopened',
        'Reopened: $reason',
      ),
    );
  }

  /// Shows the comment in the timeline at once, then sends it. If the server
  /// refuses, it disappears again and the error is rethrown so the box can put
  /// the text back.
  Future<void> _comment(String text) async {
    final key = widget.incidentKey;
    final container = ProviderScope.containerOf(context, listen: false);
    final entry = TimelineEntry(
      eventType: 'comment',
      message: text,
      actorName: ref
          .read(myProfileProvider(key.workspaceId))
          .value
          ?.displayName,
      createdAt: DateTime.now(),
    );
    setState(() {
      _timelineBase = widget.detail.timeline.length;
      _comments.add(entry);
    });
    try {
      await client.incident.addComment(key.workspaceId, key.incidentId, text);
    } catch (error) {
      if (mounted) {
        setState(() => _comments.remove(entry));
        showMessage(context, errorMessage(error));
      }
      rethrow;
    }
    container.invalidate(incidentProvider(key));
  }

  /// The stars change at once and go back if the server refuses.
  void _rate(int stars) {
    final key = widget.incidentKey;
    unawaited(
      _change(
        () => client.incident.rateIncident(
          key.workspaceId,
          key.incidentId,
          stars,
        ),
        patch: (detail) =>
            detail.copyWith(incident: detail.incident.copyWith(rating: stars)),
      ),
    );
  }

  Future<void> _assign() async {
    final key = widget.incidentKey;
    final memberId = await pickResponder(context, key);
    if (memberId == null || !mounted) return;
    await _change(
      () => client.admin.assignManually(
        key.workspaceId,
        key.incidentId,
        memberId,
      ),
    );
  }

  Future<void> _reject() async {
    final reason = await askText(
      context,
      title: Strings.rejectTitle,
      label: Strings.rejectReason,
      confirm: Strings.reject,
    );
    if (reason == null || !mounted) return;
    final key = widget.incidentKey;
    await _change(
      () => client.admin.rejectResolution(
        key.workspaceId,
        key.incidentId,
        reason,
      ),
    );
  }

  Future<void> _editTriage() async {
    final key = widget.incidentKey;
    final WorkspaceMetadata metadata;
    try {
      metadata = await client.admin.workspaceMetadata(key.workspaceId);
    } catch (error) {
      if (mounted) showMessage(context, errorMessage(error));
      return;
    }
    if (!mounted) return;
    final choice = await pickTriage(context, widget.detail.incident, metadata);
    if (choice == null || !mounted) return;
    await _change(
      () => client.admin.updateTriage(
        key.workspaceId,
        key.incidentId,
        choice.category,
        choice.priority,
        choice.zone,
      ),
    );
  }

  List<Widget> _photos(int count, {required bool proof}) => [
    Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (var i = 0; i < count; i++)
          _Photo((
            workspaceId: widget.incidentKey.workspaceId,
            incidentId: widget.incidentKey.incidentId,
            index: i,
            proof: proof,
          )),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = _detail;
    final incident = detail.incident;
    final key = widget.incidentKey;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding:
          const EdgeInsets.all(AppSpacing.lg) +
          EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusPill(incident.status),
            if (incident.triageSource != null) PriorityPill(incident.priority),
            DueLabel(incident, withResult: true),
            if (incident.supportCount > 0)
              Pill(
                icon: Icons.group_outlined,
                label: Strings.alsoAffected(incident.supportCount),
                color: AppColors.accentLight,
              ),
          ],
        ),
        if (incident.duplicateOfId != null) ...[
          const SizedBox(height: AppSpacing.md),
          _Notice(
            icon: Icons.merge_type,
            color: AppColors.accentLight,
            title: Strings.alreadyReported,
            body: switch (detail.originalStatus) {
              final status? => Strings.originalIs(
                Strings.statuses[status.name]!.toLowerCase(),
              ),
              null => null,
            },
          ),
        ],
        if (incident.needsManualAssignment &&
            incident.status == IncidentStatus.triaged) ...[
          const SizedBox(height: AppSpacing.md),
          const _Notice(
            icon: Icons.priority_high,
            color: AppColors.critical,
            title: Strings.needsAssignment,
          ),
        ],
        if (detail.canRate || incident.rating != null) ...[
          const SizedBox(height: AppSpacing.md),
          RatingCard(incident.rating, onRate: detail.canRate ? _rate : null),
        ],
        if (detail.isAssignee && detail.task != null) ...[
          const SizedBox(height: AppSpacing.md),
          TaskControls(detail.task!, onIncident: true),
        ],
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(incident.description, style: theme.textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.md),
              Text(
                '${incident.zoneName ?? ''} · '
                '${Strings.reportedBy(detail.reporterName)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        if (incident.triageSource != null) ...[
          const SizedBox(height: AppSpacing.md),
          _TriageCard(incident),
        ],
        if (incident.photoUrls.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          ..._photos(incident.photoUrls.length, proof: false),
        ],
        if (detail.canAddPhoto) ...[
          const SizedBox(height: AppSpacing.md),
          ActionButton(
            style: ActionStyle.outlined,
            icon: Icons.add_a_photo_outlined,
            label: Strings.addPhoto,
            onPressed: _busy ? null : _addPhotos,
          ),
        ],
        if (detail.assigneeName != null || detail.canAssign) ...[
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Text(Strings.assignee, style: theme.textTheme.labelLarge),
                Text(
                  detail.assigneeName ?? Strings.unassigned,
                  style: theme.textTheme.titleMedium,
                ),
                if (incident.status == IncidentStatus.assigned &&
                    !detail.isAssignee)
                  if (detail.task case final task?)
                    Countdown(task.acceptDeadline),
                if (detail.canAssign)
                  ActionButton(
                    style: ActionStyle.outlined,
                    icon: Icons.person_add_alt,
                    label: detail.assigneeName == null
                        ? Strings.assign
                        : Strings.reassign,
                    onPressed: _busy ? null : _assign,
                  ),
              ],
            ),
          ),
        ],
        if (detail.proofCount > 0) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(Strings.proof, style: theme.textTheme.titleMedium),
          if (detail.resolutionNote case final note?) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(note, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: AppSpacing.md),
          ..._photos(detail.proofCount, proof: true),
        ],
        if (detail.canReview) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: ActionButton(
                  style: ActionStyle.outlined,
                  label: Strings.reject,
                  onPressed: _busy ? null : _reject,
                ),
              ),
              Expanded(
                child: ActionButton(
                  label: Strings.verify,
                  onPressed: _busy
                      ? null
                      : () => _change(
                          () => client.admin.verifyResolution(
                            key.workspaceId,
                            key.incidentId,
                          ),
                          patch: _became(
                            IncidentStatus.verified,
                            'verified',
                            'Resolution verified',
                            canReopen: true,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
        if (detail.canEditTriage)
          ActionButton(
            style: ActionStyle.text,
            icon: Icons.tune,
            label: Strings.editTriage,
            onPressed: _busy ? null : _editTriage,
          ),
        if (detail.canReopen)
          ActionButton(
            style: ActionStyle.outlined,
            icon: Icons.replay,
            label: Strings.reopen,
            onPressed: _busy ? null : _reopen,
          ),
        if (detail.canUnmerge)
          ActionButton(
            style: ActionStyle.text,
            icon: Icons.call_split,
            label: Strings.unmerge,
            onPressed: _busy
                ? null
                : () => _change(
                    () => client.admin.unmergeDuplicate(
                      key.workspaceId,
                      key.incidentId,
                    ),
                  ),
          ),
        if (_busy) ...[
          const SizedBox(height: AppSpacing.md),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: AppSpacing.xl),
        Text(Strings.timeline, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        for (final (index, entry) in detail.timeline.indexed)
          _TimelineRow(entry, last: index == detail.timeline.length - 1),
        if (detail.canComment) _CommentBox(onSend: _comment),
        if (detail.canCancel) ...[
          const SizedBox(height: AppSpacing.lg),
          ActionButton(
            style: ActionStyle.text,
            label: Strings.cancelIncident,
            onPressed: _busy ? null : _cancel,
          ),
        ],
      ],
    );
  }
}

/// The reporter's stars for the work. Only they can change them.
class RatingCard extends StatelessWidget {
  const RatingCard(this.rating, {super.key, this.onRate});

  final int? rating;
  final ValueChanged<int>? onRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            onRate == null ? Strings.reporterRating : Strings.rateTitle,
            style: theme.textTheme.titleMedium,
          ),
          Stars(rating ?? 0, onRate: onRate, size: onRate == null ? 22 : 30),
          if (onRate != null && rating != null)
            Text(
              Strings.ratedThanks,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

/// Something about this incident that should not be missed.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.color,
    required this.title,
    this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        children: [
          IconBadge(icon, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                if (body case final body?)
                  Text(body, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the triage rules decided, and why it can be trusted: it says who.
class _TriageCard extends StatelessWidget {
  const _TriageCard(this.incident);

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppColors.textMuted,
    );
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 104, child: Text(label, style: muted)),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
    final skills = incident.requiredSkills.map(Strings.keyLabel).join(', ');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            incident.triageSource == TriageSource.rules
                ? Strings.triageByRules
                : Strings.triageByAdmin,
            style: theme.textTheme.titleMedium,
          ),
          row(Strings.category, Strings.keyLabel(incident.categoryKey ?? '')),
          row(Strings.skillsNeeded, skills.isEmpty ? Strings.anySkill : skills),
        ],
      ),
    );
  }
}

class _Photo extends ConsumerWidget {
  const _Photo(this.photoKey);

  final PhotoKey photoKey;

  static const _side = 104.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = photoProvider(photoKey);
    final photo = ref.watch(provider);
    final pixels = (_side * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: AppRadius.control,
      child: Material(
        color: AppColors.surface,
        child: SizedBox.square(
          dimension: _side,
          child: photo.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => IconButton(
              tooltip: Strings.retry,
              onPressed: () => ref.invalidate(provider),
              icon: const Icon(Icons.broken_image_outlined),
            ),
            data: (bytes) => InkWell(
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => Dialog(
                  insetPadding: const EdgeInsets.all(AppSpacing.lg),
                  clipBehavior: Clip.antiAlias,
                  child: InteractiveViewer(child: Image.memory(bytes)),
                ),
              ),
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                cacheWidth: pixels,
                semanticLabel: Strings.photo,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow(this.entry, {required this.last});

  final TimelineEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Icon(
                  entry.eventType == 'comment'
                      ? Icons.chat_bubble
                      : Icons.circle,
                  size: 10,
                  color: AppColors.accent,
                ),
              ),
              if (!last)
                const Expanded(
                  child: SizedBox(
                    width: 2,
                    child: ColoredBox(color: AppColors.outline),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.eventType == 'comment')
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.card,
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          entry.message,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    Text(entry.message, style: theme.textTheme.bodyMedium),
                  Text(
                    '${entry.actorName ?? Strings.system} · '
                    '${formatTime(entry.createdAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Where anyone who can see the incident leaves a short note.
class _CommentBox extends StatefulWidget {
  const _CommentBox({required this.onSend});

  final Future<void> Function(String text) onSend;

  @override
  State<_CommentBox> createState() => _CommentBoxState();
}

class _CommentBoxState extends State<_CommentBox> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The text leaves the box at once. If sending fails it comes back.
  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    HapticFeedback.selectionClick();
    widget.onSend(text).catchError((Object _) {
      if (mounted && _controller.text.isEmpty) _controller.text = text;
    });
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.sm,
    children: [
      Expanded(
        child: TextField(
          controller: _controller,
          maxLength: 500,
          minLines: 1,
          maxLines: 4,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _send(),
          decoration: const InputDecoration(
            hintText: Strings.commentHint,
            labelText: Strings.addComment,
            counterText: '',
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: IconButton.filled(
          tooltip: Strings.sendComment,
          onPressed: _send,
          icon: const Icon(Icons.send),
        ),
      ),
    ],
  );
}
