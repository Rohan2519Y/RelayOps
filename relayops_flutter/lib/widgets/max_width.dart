// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Keeps a screen's content a readable width on tablets and desktops.
///
/// Use [shrinkHeight] in a slot that must not grow, such as a bottom bar.
class MaxWidth extends StatelessWidget {
  const MaxWidth({
    super.key,
    required this.child,
    this.width = 720,
    this.shrinkHeight = false,
  });

  final Widget child;
  final double width;
  final bool shrinkHeight;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: shrinkHeight ? 1 : null,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
