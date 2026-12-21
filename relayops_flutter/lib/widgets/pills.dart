// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:relayops_client/relayops_client.dart';

import 'motion.dart';
import '../core/strings.dart';
import '../core/theme.dart';

/// A small coloured label. Lighter to build than a Material chip.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: const BorderRadius.all(Radius.circular(20)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    ),
  );
}

/// Cross-fades to the new label, so a live change is noticed.
class _Changing extends StatelessWidget {
  const _Changing(this.pill);

  final Pill pill;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: motion,
    child: KeyedSubtree(key: ValueKey(pill.label), child: pill),
  );
}

class RolePill extends StatelessWidget {
  const RolePill(this.role, {super.key});

  final MemberRole role;

  @override
  Widget build(BuildContext context) => Pill(
    label: Strings.roles[role.name]!,
    color: AppColors.accentLight,
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final IncidentStatus status;

  @override
  Widget build(BuildContext context) => _Changing(
    Pill(
      label: Strings.statuses[status.name]!,
      color: switch (status) {
        IncidentStatus.resolved || IncidentStatus.verified => AppColors.low,
        IncidentStatus.inProgress ||
        IncidentStatus.accepted => AppColors.medium,
        IncidentStatus.cancelled ||
        IncidentStatus.rejected => AppColors.textMuted,
        _ => AppColors.accentLight,
      },
    ),
  );
}

/// Priority is shown by colour and by name, so colour is never the only cue.
class PriorityPill extends StatelessWidget {
  const PriorityPill(this.priority, {super.key});

  final Priority priority;

  @override
  Widget build(BuildContext context) => _Changing(
    Pill(
      label: Strings.priorities[priority.name]!,
      color: AppColors.priority(priority),
      icon: Icons.flag_rounded,
    ),
  );
}
