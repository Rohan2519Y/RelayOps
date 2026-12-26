import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The app icon. `web/index.html` draws the same one while the app loads.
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
      child: const CustomPaint(painter: _HubPainter()),
    ),
  );
}

/// A hub with six people around it, one of them asking for help.
class _HubPainter extends CustomPainter {
  const _HubPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Measured on the icon, which is 192 wide.
    canvas.scale(size.width / 192);
    const center = Offset(96, 96);
    final white = Paint()
      ..color = Colors.white
      ..strokeWidth = 7;
    final people = [
      for (var i = 0; i < 6; i++)
        center + Offset.fromDirection((i * 60 - 90) * math.pi / 180, 53),
    ];
    for (final person in people) {
      canvas.drawLine(center, person, white);
    }
    for (final (index, person) in people.indexed) {
      canvas.drawCircle(
        person,
        11.5,
        index == 1 ? (Paint()..color = const Color(0xFFFFC83D)) : white,
      );
    }
    canvas
      ..drawCircle(center, 18.5, white)
      ..drawCircle(center, 8, Paint()..color = const Color(0xFF5A8FFF));
  }

  @override
  bool shouldRepaint(_HubPainter oldDelegate) => false;
}
