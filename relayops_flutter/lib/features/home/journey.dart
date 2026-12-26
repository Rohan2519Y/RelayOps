import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/motion.dart';
import '../../widgets/pills.dart';

/// One example report going through the four steps, drawn with the same parts
/// as the real thing. With reduced motion it shows the finished report.
class Journey extends StatefulWidget {
  const Journey({super.key});

  @override
  State<Journey> createState() => _JourneyState();
}

class _JourneyState extends State<Journey> {
  static const _steps = Strings.homeSteps;
  static const _statuses = [
    IncidentStatus.reported,
    IncidentStatus.assigned,
    IncidentStatus.inProgress,
    IncidentStatus.verified,
  ];

  Timer? _timer;
  var _step = 0;
  var _pause = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _timer?.cancel();
      _timer = null;
      _step = _steps.length - 1;
    } else {
      _timer ??= Timer.periodic(const Duration(milliseconds: 1800), _tick);
    }
  }

  void _tick(Timer timer) {
    // The finished report stays a little longer.
    if (_step == _steps.length - 1 && _pause++ < 2) return;
    setState(() {
      _pause = 0;
      _step = (_step + 1) % _steps.length;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Strings.homeExample, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              StatusPill(_statuses[_step]),
              const PriorityPill(Priority.high),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final (index, (title, text)) in _steps.indexed)
            _Step(
              number: index + 1,
              title: title,
              text: text,
              done: index <= _step,
              last: index == _steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.text,
    required this.done,
    required this.last,
  });

  final int number;
  final String title;
  final String text;
  final bool done;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: motion,
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? AppColors.accent : AppColors.surfaceHigh,
                ),
                child: Text(
                  '$number',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: done ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
              if (!last)
                Expanded(
                  child: AnimatedContainer(
                    duration: motion,
                    width: 2,
                    color: done ? AppColors.accent : AppColors.outline,
                  ),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: AppSpacing.xs,
                bottom: last ? 0 : AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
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
