// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 80});

  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.accentLight, AppColors.accent],
      ),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: SizedBox.square(
      dimension: size,
      child: Icon(Icons.hub_outlined, size: size * 0.55, color: Colors.white),
    ),
  );
}
