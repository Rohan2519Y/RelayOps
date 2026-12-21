// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// How long the app's small transitions take.
const motion = Duration(milliseconds: 250);

/// Fades its child in once, when it first appears. Rebuilds do not replay it.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _Once(
    builder: (opacity) => FadeTransition(opacity: opacity, child: child),
  );
}

/// [FadeIn] for a sliver.
class SliverFadeIn extends StatelessWidget {
  const SliverFadeIn({super.key, required this.sliver});

  final Widget sliver;

  @override
  Widget build(BuildContext context) => _Once(
    builder: (opacity) =>
        SliverFadeTransition(opacity: opacity, sliver: sliver),
  );
}

class _Once extends StatefulWidget {
  const _Once({required this.builder});

  final Widget Function(Animation<double> opacity) builder;

  @override
  State<_Once> createState() => _OnceState();
}

class _OnceState extends State<_Once> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: motion)
    ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}
