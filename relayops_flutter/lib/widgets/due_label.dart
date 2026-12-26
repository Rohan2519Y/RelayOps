import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:relayops_client/relayops_client.dart';

import '../core/due.dart';
import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';

/// Ticks for every label on screen with a single timer, which only runs while
/// somebody listens.
class _Clock extends ChangeNotifier {
  Timer? _timer;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(
      const Duration(seconds: 20),
      (_) => notifyListeners(),
    );
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _timer?.cancel();
    _timer = null;
  }
}

final _clock = _Clock();

/// The time left until a report should be resolved, or how late it is. Empty
/// when no target time is running. With [withResult] it also says of a finished
/// report whether it was in time.
class DueLabel extends StatelessWidget {
  const DueLabel(this.incident, {super.key, this.withResult = false});

  final Incident incident;
  final bool withResult;

  @override
  Widget build(BuildContext context) {
    final due = incident.dueAt;
    if (due == null) return const SizedBox.shrink();
    if (isTimed(incident)) {
      return ListenableBuilder(
        listenable: _clock,
        builder: (_, _) {
          final left = due.difference(DateTime.now());
          if (left.isNegative) {
            return _Text(
              Icons.alarm,
              Strings.late(formatDuration(-left.inSeconds)),
              AppColors.critical,
            );
          }
          return _Text(
            Icons.schedule,
            left.inMinutes < 1
                ? Strings.dueNow
                : Strings.timeLeft(formatDuration(left.inSeconds)),
            left.inMinutes < 30 ? AppColors.high : AppColors.textMuted,
          );
        },
      );
    }
    final resolved = incident.resolvedAt;
    if (!withResult || resolved == null || incident.duplicateOfId != null) {
      return const SizedBox.shrink();
    }
    return resolved.isAfter(due)
        ? const _Text(Icons.alarm, Strings.fixedLate, AppColors.high)
        : const _Text(Icons.check, Strings.fixedInTime, AppColors.low);
  }
}

class _Text extends StatelessWidget {
  const _Text(this.icon, this.text, this.color);

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.xs,
    children: [
      Icon(icon, size: 14, color: color),
      Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}
