// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

enum ActionStyle { filled, outlined, text }

/// A button that shows a spinner from the tap until its action has finished.
class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = ActionStyle.filled,
  });

  final String label;
  final IconData? icon;
  final ActionStyle style;

  /// Null disables the button.
  final Future<void> Function()? onPressed;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  var _running = false;

  Future<void> _run() async {
    setState(() => _running = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = _running || widget.onPressed == null ? null : _run;
    final spinner = SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        semanticsLabel: widget.label,
      ),
    );
    final child = _running && widget.icon == null
        ? spinner
        : Text(widget.label);
    final icon = switch (widget.icon) {
      null => null,
      final data => _running ? spinner : Icon(data),
    };
    return switch (widget.style) {
      ActionStyle.filled => FilledButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: child,
      ),
      ActionStyle.outlined => OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: child,
      ),
      ActionStyle.text => TextButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: child,
      ),
    };
  }
}
