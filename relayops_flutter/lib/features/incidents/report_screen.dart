// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../client.dart';
import '../../core/errors.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/states.dart';
import 'incident_providers.dart';
import 'nearby_problems.dart';
import 'photos.dart';

const _maxPhotos = 3;

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, required this.workspaceId});

  final int workspaceId;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  final _photos = <({XFile file, Uint8List bytes})>[];
  String? _zone;
  var _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _addPhotos() async {
    final picked = await pickPhotos(
      context,
      limit: _maxPhotos - _photos.length,
    );
    final added = [
      for (final file in picked) (file: file, bytes: await file.readAsBytes()),
    ];
    if (mounted) setState(() => _photos.addAll(added));
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final workspaceId = widget.workspaceId;
    try {
      final incident = await client.incident.createIncident(
        workspaceId,
        _text.text.trim(),
        _zone!,
      );
      // The report is safe now; a photo that fails can be added again later.
      final results = await Future.wait([
        for (final photo in _photos)
          uploadPhoto(workspaceId, incident.id!, photo.file).then(
            (_) => true,
            onError: (_) => false,
          ),
      ]);
      final photoFailed = results.contains(false);
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      ref.invalidate(incidentListProvider);
      if (photoFailed) showMessage(context, Strings.photoFailed);
      context.go(Routes.incident(workspaceId, incident.id!), extra: incident);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(context, errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = zonesProvider(widget.workspaceId);
    final zones = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.reportIssue)),
      body: zones.when(
        loading: () => const SkeletonList(count: 2),
        error: (error, _) => ErrorRetry(
          error: error,
          onRetry: () => ref.invalidate(provider),
        ),
        data: (zones) => Form(
          key: _form,
          child: FormPage(
            children: [
              TextFormField(
                controller: _text,
                maxLength: 1000,
                minLines: 4,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: Strings.whatHappened,
                  alignLabelWithHint: true,
                ),
                // An error goes away as soon as it is put right.
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                validator: (value) => (value?.trim().length ?? 0) < 3
                    ? Strings.reportError
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _zone,
                dropdownColor: AppColors.surfaceHigh,
                decoration: const InputDecoration(labelText: Strings.zone),
                items: [
                  for (final zone in zones)
                    DropdownMenuItem(value: zone, child: Text(zone)),
                ],
                onChanged: (value) => setState(() => _zone = value),
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                validator: (value) => value == null ? Strings.zoneError : null,
              ),
              if (_zone case final zone?)
                NearbyProblems(workspaceId: widget.workspaceId, zone: zone),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final photo in _photos)
                    _Thumbnail(
                      bytes: photo.bytes,
                      onRemove: _busy
                          ? null
                          : () => setState(() => _photos.remove(photo)),
                    ),
                ],
              ),
              if (_photos.length < _maxPhotos) ...[
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _addPhotos,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text(Strings.addPhoto),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              SubmitButton(
                label: Strings.send,
                busy: _busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.bytes, required this.onRemove});

  final Uint8List bytes;
  final VoidCallback? onRemove;

  static const _side = 88.0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ClipRRect(
        borderRadius: AppRadius.control,
        child: Image.memory(
          bytes,
          width: _side,
          height: _side,
          fit: BoxFit.cover,
          // Decode near the size it is shown, not at full size.
          cacheWidth: (_side * MediaQuery.devicePixelRatioOf(context)).round(),
          semanticLabel: Strings.photo,
        ),
      ),
      Positioned(
        top: 0,
        right: 0,
        child: IconButton.filledTonal(
          tooltip: Strings.removePhoto,
          visualDensity: VisualDensity.compact,
          iconSize: 16,
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ),
    ],
  );
}
