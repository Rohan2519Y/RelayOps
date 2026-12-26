// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// A rounded surface, tappable when [onTap] is given.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.card,
      side: BorderSide(
        color: selected ? AppColors.accent : AppColors.outline,
        width: selected ? 2 : 1,
      ),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: child,
      ),
    ),
  );
}

/// An icon on a tinted square.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.color = AppColors.accentLight,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: SizedBox.square(
      dimension: size,
      child: Icon(icon, color: color, size: size * 0.55),
    ),
  );
}

/// The icon that stands for a workspace template.
IconData templateIcon(String templateKey) => switch (templateKey) {
  'facility' => Icons.apartment_outlined,
  'event' => Icons.festival_outlined,
  _ => Icons.workspaces_outline,
};
