// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';

/// One to five stars, or an average with halves. With [onRate] they can be
/// tapped.
class Stars extends StatelessWidget {
  const Stars(this.value, {super.key, this.onRate, this.size = 20});

  final num value;
  final double size;
  final ValueChanged<int>? onRate;

  @override
  Widget build(BuildContext context) {
    Icon star(int n) => Icon(
      value >= n - 0.25
          ? Icons.star_rounded
          : value >= n - 0.75
          ? Icons.star_half_rounded
          : Icons.star_outline_rounded,
      size: size,
      color: value >= n - 0.75 ? AppColors.medium : AppColors.textMuted,
    );
    final onRate = this.onRate;
    if (onRate == null) {
      return Semantics(
        label: Strings.ratedOutOf(value),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (var n = 1; n <= 5; n++) star(n)],
          ),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var n = 1; n <= 5; n++)
          IconButton(
            tooltip: Strings.starCount(n),
            isSelected: n <= value,
            onPressed: () => onRate(n),
            icon: star(n),
          ),
      ],
    );
  }
}
