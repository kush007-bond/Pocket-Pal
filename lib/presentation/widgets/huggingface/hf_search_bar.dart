import 'dart:async';

import 'package:flutter/material.dart';

/// Swiss Minimalist search bar for HuggingFace models.
/// Features: Flat design, 1px border, square corners, high contrast.
class HFSearchBar extends StatefulWidget {
  const HFSearchBar({
    super.key,
    required this.onSearch,
    this.initialQuery,
    this.hintText = 'Search GGUF models...',
    this.debounceMs = 400,
  });

  final void Function(String query) onSearch;
  final String? initialQuery;
  final String hintText;
  final int debounceMs;

  @override
  State<HFSearchBar> createState() => _HFSearchBarState();
}

class _HFSearchBarState extends State<HFSearchBar> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSubmit() {
    _debounceTimer?.cancel();
    final query = _controller.text.trim();
    widget.onSearch(query);
    _focusNode.unfocus();
  }

  void _onClear() {
    _debounceTimer?.cancel();
    _controller.clear();
    widget.onSearch('');
    setState(() {});
  }

  void _onChanged(String value) {
    setState(() {});
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Duration(milliseconds: widget.debounceMs), () {
      final query = value.trim();
      widget.onSearch(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: _onChanged,
        onSubmitted: (_) => _onSubmit(),
        style: theme.textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          prefixIcon: Icon(Icons.search, color: colorScheme.onSurface),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close, color: colorScheme.onSurface),
                  onPressed: _onClear,
                )
              : null,
          // Swiss Minimalist: 1px solid border, square corners
          filled: false,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: colorScheme.outline, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: colorScheme.outline, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: colorScheme.onSurface, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
