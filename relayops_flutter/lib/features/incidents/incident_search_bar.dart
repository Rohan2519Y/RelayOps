import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';

/// A search box and a sort menu for an incident list. Typing waits a moment
/// before asking, so each keystroke does not reach the server.
class IncidentSearchBar extends StatefulWidget {
  const IncidentSearchBar({
    super.key,
    required this.search,
    required this.oldest,
    required this.onChanged,
  });

  final String search;
  final bool oldest;
  final void Function(String search, bool oldest) onChanged;

  @override
  State<IncidentSearchBar> createState() => _IncidentSearchBarState();
}

class _IncidentSearchBarState extends State<IncidentSearchBar> {
  late final _controller = TextEditingController(text: widget.search);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _typed(String text) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) widget.onChanged(text.trim(), widget.oldest);
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      0,
      AppSpacing.lg,
      AppSpacing.md,
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            maxLength: 60,
            onChanged: _typed,
            decoration: InputDecoration(
              hintText: Strings.searchHint,
              counterText: '',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: Strings.cancel,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _controller.clear();
                        _typed('');
                      },
                    ),
            ),
          ),
        ),
        PopupMenuButton<bool>(
          tooltip: Strings.sort,
          icon: const Icon(Icons.sort),
          initialValue: widget.oldest,
          onSelected: (oldest) =>
              widget.onChanged(_controller.text.trim(), oldest),
          itemBuilder: (_) => const [
            PopupMenuItem(value: false, child: Text(Strings.sortNewest)),
            PopupMenuItem(value: true, child: Text(Strings.sortOldest)),
          ],
        ),
      ],
    ),
  );
}
