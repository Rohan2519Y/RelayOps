// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../core/format.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/due_label.dart';
import '../../widgets/pills.dart';

class IncidentCard extends StatelessWidget {
  const IncidentCard(this.incident, {super.key, required this.onTap});

  final Incident incident;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            incident.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Text(
                  [
                    if (incident.categoryKey case final key?)
                      Strings.keyLabel(key),
                    ?incident.zoneName,
                    formatTime(incident.createdAt),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              DueLabel(incident),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              StatusPill(incident.status),
              // Before triage the priority is only a placeholder.
              if (incident.triageSource != null)
                PriorityPill(incident.priority),
              if (incident.duplicateOfId != null)
                const Pill(
                  label: Strings.duplicate,
                  color: AppColors.textMuted,
                ),
              if (incident.duplicateCount > 0)
                Pill(
                  label: Strings.reportedAgain(incident.duplicateCount),
                  color: AppColors.accentLight,
                ),
              if (incident.supportCount > 0)
                Pill(
                  icon: Icons.group_outlined,
                  label: Strings.alsoAffected(incident.supportCount),
                  color: AppColors.accentLight,
                ),
              if (incident.needsManualAssignment &&
                  incident.status == IncidentStatus.triaged)
                const Pill(
                  label: Strings.needsAssignment,
                  color: AppColors.critical,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
