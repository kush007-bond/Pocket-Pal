import 'package:flutter/material.dart';

/// Reusable loading indicator widget.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({
    super.key,
    this.size = LoadingIndicatorSize.medium,
    this.color,
    this.message,
  });

  final LoadingIndicatorSize size;
  final Color? color;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: _dimension,
            height: _dimension,
            child: CircularProgressIndicator(
              strokeWidth: _strokeWidth,
              valueColor: AlwaysStoppedAnimation(
                color ?? Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  double get _dimension {
    switch (size) {
      case LoadingIndicatorSize.small:
        return 20;
      case LoadingIndicatorSize.medium:
        return 40;
      case LoadingIndicatorSize.large:
        return 60;
    }
  }

  double get _strokeWidth {
    switch (size) {
      case LoadingIndicatorSize.small:
        return 2;
      case LoadingIndicatorSize.medium:
        return 3;
      case LoadingIndicatorSize.large:
        return 4;
    }
  }
}

enum LoadingIndicatorSize { small, medium, large }

/// Full-page loading overlay.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  final bool isLoading;
  final Widget child;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black54,
            child: LoadingIndicator(
              size: LoadingIndicatorSize.large,
              color: Colors.white,
              message: message,
            ),
          ),
      ],
    );
  }
}
