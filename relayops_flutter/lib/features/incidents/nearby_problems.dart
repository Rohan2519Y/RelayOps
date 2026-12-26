import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../client.dart';
import '../../core/errors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/motion.dart';
import '../../widgets/states.dart';
import '../workspace/workspace_providers.dart';

typedef NearbyKey = ({int workspaceId, String zone});

/// Open reports of other people in a zone. Always read fresh: it is only
/// useful if it is current.
final nearbyProvider = AsyncNotifierProvider.autoDispose
    .family<NearbyNotifier, List<NearbyProblem>, NearbyKey>(NearbyNotifier.new);

class NearbyNotifier extends AsyncNotifier<List<NearbyProblem>> {
  NearbyNotifier(this.key);

  final NearbyKey key;

  @override
  Future<List<NearbyProblem>> build() {
    ref.watch(authUserIdProvider);
    return client.incident.listNearby(key.workspaceId, key.zone);
  }

  void _put(NearbyProblem problem) => state = AsyncData([
    for (final p in state.value ?? <NearbyProblem>[])
      p.incidentId == problem.incidentId ? problem : p,
  ]);

  /// Shows it at once, and takes it back if the server refuses.
  Future<void> join(NearbyProblem problem) async {
    _put(problem.copyWith(joined: true, people: problem.people + 1));
    try {
      final people = await client.incident.supportIncident(
        key.workspaceId,
        problem.incidentId,
      );
      if (ref.mounted) _put(problem.copyWith(joined: true, people: people));
    } catch (_) {
      if (ref.mounted) _put(problem);
      rethrow;
    }
  }
}

/// "Is it one of these?" under the zone of a new report. It never stands in
/// the way: while it loads, fails or finds nothing, there is nothing to see.
class NearbyProblems extends ConsumerWidget {
  const NearbyProblems({
    super.key,
    required this.workspaceId,
    required this.zone,
  });

  final int workspaceId;
  final String zone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = nearbyProvider((workspaceId: workspaceId, zone: zone));
    final problems = ref.watch(provider).value ?? const [];
    if (problems.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return FadeIn(
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(Strings.nearbyTitle, style: theme.textTheme.titleMedium),
            Text(
              Strings.nearbyHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            for (final problem in problems)
              NearbyCard(
                problem,
                key: ValueKey(problem.incidentId),
                onJoin: () async {
                  unawaited(HapticFeedback.mediumImpact());
                  try {
                    await ref.read(provider.notifier).join(problem);
                  } catch (error) {
                    if (context.mounted) {
                      showMessage(context, errorMessage(error));
                    }
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class NearbyCard extends StatelessWidget {
  const NearbyCard(this.problem, {super.key, required this.onJoin});

  final NearbyProblem problem;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  problem.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${Strings.statuses[problem.status.name]} · '
                  '${Strings.peopleAffected(problem.people)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                if (problem.joined)
                  Text(
                    Strings.joinedHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.low,
                    ),
                  ),
              ],
            ),
          ),
          if (problem.joined)
            const Icon(Icons.check_circle_rounded, color: AppColors.low)
          else
            OutlinedButton(
              // The theme makes buttons as wide as the screen.
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: onJoin,
              child: const Text(Strings.meToo),
            ),
        ],
      ),
    );
  }
}
