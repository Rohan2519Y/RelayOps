// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../client.dart';
import '../../core/cache.dart';
import '../../core/format.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/motion.dart';
import '../../widgets/stars.dart';
import '../../widgets/states.dart';
import '../workspace/data_providers.dart';
import '../workspace/workspace_providers.dart';

const _days = 14;

/// The last two weeks of activity, read by the server in one request.
final analyticsProvider = FutureProvider.autoDispose
    .family<AnalyticsSummary, int>((ref, workspaceId) {
      ref.watch(authUserIdProvider);
      return ref.cached(client.admin.analytics(workspaceId, _days));
    });

class AnalyticsTab extends ConsumerWidget {
  const AnalyticsTab(this.workspaceId, {super.key});

  final int workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = analyticsProvider(workspaceId);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ref
            .watch(provider)
            .when(
              skipError: true,
              loading: () => const SkeletonList(count: 3),
              error: (error, _) => ErrorRetry(
                error: error,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (summary) => FadeIn(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(provider.future),
                  child: _Body(workspaceId, summary),
                ),
              ),
            ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body(this.workspaceId, this.summary);

  final int workspaceId;
  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final labels = {
      for (final c
          in ref.watch(metadataProvider(workspaceId)).value?.categories ??
              <Option>[])
        c.key: c.label,
    };
    if (summary.reported == 0 && summary.resolved == 0) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          EmptyState(
            icon: Icons.insights_outlined,
            title: Strings.noAnalytics,
            message: Strings.noAnalyticsHint,
          ),
        ],
      );
    }
    final average = summary.averageResolveSeconds;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            _Stat(
              Strings.reportedLabel,
              '${summary.reported}',
              AppColors.accentLight,
            ),
            _Stat(Strings.resolvedLabel, '${summary.resolved}', AppColors.low),
            _Stat(
              Strings.averageResolve,
              average == null ? Strings.noValue : formatDuration(average),
              AppColors.text,
            ),
          ],
        ),
        if (summary.repeats.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          RepeatsCard([
            for (final r in summary.repeats)
              (
                name: Strings.categoryIn(
                  labels[r.categoryKey] ?? Strings.keyLabel(r.categoryKey),
                  r.zoneName,
                ),
                count: r.count,
              ),
          ]),
        ],
        if (summary.averageRating case final rating?) ...[
          const SizedBox(height: AppSpacing.lg),
          _RatingSummary(rating, summary.ratings),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Strings.dailyActivity, style: theme.textTheme.titleMedium),
                Text(
                  Strings.last14Days,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Row(
                  spacing: AppSpacing.lg,
                  children: [
                    _Legend(Strings.reportedLabel, AppColors.accentLight),
                    _Legend(Strings.resolvedLabel, AppColors.low),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _DayChart(summary.days),
              ],
            ),
          ),
        ),
        if (summary.categories.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _Ranking(
            title: Strings.byCategory,
            rows: [
              for (final c in summary.categories)
                NamedCount(name: labels[c.name] ?? c.name, count: c.count),
            ],
            color: AppColors.accentLight,
          ),
        ],
        if (summary.zones.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _Ranking(
            title: Strings.byZone,
            rows: summary.zones,
            color: AppColors.accentLight,
          ),
        ],
        if (summary.responders.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _Ranking(
            title: Strings.topResponders,
            rows: summary.responders,
            color: AppColors.low,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

/// Problems worth fixing at the cause.
class RepeatsCard extends StatelessWidget {
  const RepeatsCard(this.rows, {super.key});

  final List<({String name, int count})> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Text(Strings.repeatsTitle, style: theme.textTheme.titleMedium),
            Text(
              Strings.repeatsHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            for (final row in rows)
              Row(
                spacing: AppSpacing.md,
                children: [
                  const Icon(
                    Icons.repeat_rounded,
                    size: 20,
                    color: AppColors.high,
                  ),
                  Expanded(
                    child: Text(row.name, style: theme.textTheme.bodyMedium),
                  ),
                  Text(
                    Strings.times(row.count),
                    style: theme.textTheme.labelLarge,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  const _RatingSummary(this.average, this.count);

  final double average;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Strings.averageRating,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    Strings.fromRatings(count),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              average.toStringAsFixed(1),
              style: theme.textTheme.titleLarge,
            ),
            ExcludeSemantics(child: Stars(average)),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: AppCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            children: [
              Text(
                value,
                maxLines: 1,
                style: theme.textTheme.titleLarge?.copyWith(color: color),
              ),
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
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.xs,
    children: [
      Icon(Icons.square_rounded, size: 12, color: color),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

/// Two bars per day. Painted by hand: no chart package is needed.
class _DayChart extends StatelessWidget {
  const _DayChart(this.days);

  final List<DayCount> days;

  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: AppColors.textMuted);
    return Semantics(
      label:
          '${Strings.dailyActivity}: '
          '${days.fold(0, (n, d) => n + d.reported)} ${Strings.reportedLabel}, '
          '${days.fold(0, (n, d) => n + d.resolved)} ${Strings.resolvedLabel}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            RepaintBoundary(
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: CustomPaint(painter: _BarsPainter(days)),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                for (final d in days)
                  Expanded(
                    child: Text(
                      _weekdays[d.day.weekday - 1],
                      textAlign: TextAlign.center,
                      style: style,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.days);

  final List<DayCount> days;

  @override
  void paint(Canvas canvas, Size size) {
    final top = days.fold(
      1,
      (m, d) => d.reported > m
          ? d.reported
          : d.resolved > m
          ? d.resolved
          : m,
    );
    final grid = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final slot = size.width / days.length;
    final bar = (slot - 6) / 2;
    final reported = Paint()..color = AppColors.accentLight;
    final resolved = Paint()..color = AppColors.low;
    void draw(double x, int value, Paint paint) {
      if (value == 0) return;
      final height = size.height * value / top;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, size.height - height, bar, height),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        paint,
      );
    }

    for (final (i, d) in days.indexed) {
      final x = i * slot + 3;
      draw(x, d.reported, reported);
      draw(x + bar, d.resolved, resolved);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.days != days;
}

/// Horizontal bars, longest first.
class _Ranking extends StatelessWidget {
  const _Ranking({
    required this.title,
    required this.rows,
    required this.color,
  });

  final String title;
  final List<NamedCount> rows;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = rows.fold(1, (m, r) => r.count > m ? r.count : m);
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        row.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: row.count / top),
                          duration: motion * 2,
                          builder: (_, value, _) => LinearProgressIndicator(
                            value: value,
                            minHeight: 10,
                            color: color,
                            backgroundColor: AppColors.surfaceHigh,
                          ),
                        ),
                      ),
                    ),
                    Text('${row.count}', style: theme.textTheme.labelLarge),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
