// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/states.dart';
import '../workspace/data_providers.dart';

/// Responders ranked for an incident. Returns the chosen member id.
Future<int?> pickResponder(BuildContext context, CandidateQuery query) =>
    showAppSheet<int>(
      context,
      title: Strings.chooseResponder,
      builder: (_) => _Candidates(query),
    );

class _Candidates extends ConsumerWidget {
  const _Candidates(this.query);

  final CandidateQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = candidatesProvider(query);
    final theme = Theme.of(context);
    return ref
        .watch(provider)
        .when(
          skipError: true,
          loading: () => const SizedBox(height: 240, child: SkeletonList()),
          error: (error, _) => ErrorRetry(
            error: error,
            onRetry: () => ref.invalidate(provider),
          ),
          data: (candidates) => candidates.isEmpty
              ? const EmptyState(
                  icon: Icons.person_off_outlined,
                  title: Strings.noResponders,
                  message: Strings.noRespondersHint,
                )
              : Column(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final candidate in candidates)
                      AppCard(
                        onTap: () => Navigator.pop(
                          context,
                          candidate.member.memberId,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    candidate.member.displayName,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${Strings.availabilities[candidate.member.availability.name]} · ${candidate.reason}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      // A warning that this is a poor fit.
                                      color:
                                          candidate.skillMatch == 0 ||
                                              candidate.member.availability !=
                                                  Availability.available
                                          ? AppColors.medium
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Strings.score(candidate.score),
                              style: theme.textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        );
  }
}

typedef TriageChoice = ({String category, Priority priority, String zone});

Future<TriageChoice?> pickTriage(
  BuildContext context,
  Incident incident,
  WorkspaceMetadata metadata,
) => showAppSheet<TriageChoice>(
  context,
  title: Strings.editTriage,
  builder: (_) => _TriageForm(incident, metadata),
);

class _TriageForm extends StatefulWidget {
  const _TriageForm(this.incident, this.metadata);

  final Incident incident;
  final WorkspaceMetadata metadata;

  @override
  State<_TriageForm> createState() => _TriageFormState();
}

class _TriageFormState extends State<_TriageForm> {
  late var _category = widget.incident.categoryKey;
  late var _priority = widget.incident.priority;
  late var _zone = widget.incident.zoneName;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      DropdownButtonFormField(
        initialValue: _category,
        dropdownColor: AppColors.surfaceHigh,
        decoration: const InputDecoration(labelText: Strings.category),
        items: [
          for (final c in widget.metadata.categories)
            DropdownMenuItem(value: c.key, child: Text(c.label)),
        ],
        onChanged: (value) => _category = value,
      ),
      DropdownButtonFormField(
        initialValue: _priority,
        dropdownColor: AppColors.surfaceHigh,
        decoration: const InputDecoration(labelText: Strings.priority),
        items: [
          for (final p in Priority.values)
            DropdownMenuItem(
              value: p,
              child: Text(Strings.priorities[p.name]!),
            ),
        ],
        onChanged: (value) => _priority = value!,
      ),
      DropdownButtonFormField(
        initialValue: _zone,
        dropdownColor: AppColors.surfaceHigh,
        decoration: const InputDecoration(labelText: Strings.zone),
        items: [
          for (final z in widget.metadata.zones)
            DropdownMenuItem(value: z, child: Text(z)),
        ],
        onChanged: (value) => _zone = value,
      ),
      FilledButton(
        onPressed: () {
          final category = _category;
          final zone = _zone;
          if (category == null || zone == null) return;
          Navigator.pop<TriageChoice>(context, (
            category: category,
            priority: _priority,
            zone: zone,
          ));
        },
        child: const Text(Strings.save),
      ),
    ],
  );
}
