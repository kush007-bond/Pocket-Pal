// Card widget templates for Pocket Pal
// Consistent card styling across the app

import 'package:flutter/material.dart';

/// Base card with consistent styling.
///
/// All cards in the app should extend from this for consistency.
class PocketPalCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final double? elevation;

  const PocketPalCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: elevation ?? 1,
      color: backgroundColor ?? theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}

/// Info card for displaying key-value information.
class InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;

  const InfoCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PocketPalCard(
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (iconColor ?? theme.colorScheme.primary).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: iconColor ?? theme.colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Action card with prominent call-to-action.
class ActionCard extends StatelessWidget {
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;
  final IconData? icon;
  final Color? accentColor;

  const ActionCard({
    super.key,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accentColor ?? theme.colorScheme.primary;

    return PocketPalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: color,
              ),
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}

/// Warning/Info banner card.
class BannerCard extends StatelessWidget {
  final String message;
  final BannerType type;
  final VoidCallback? onDismiss;
  final String? actionLabel;
  final VoidCallback? onAction;

  const BannerCard({
    super.key,
    required this.message,
    this.type = BannerType.info,
    this.onDismiss,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: type.backgroundColor(theme),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: type.borderColor(theme),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            type.icon,
            color: type.iconColor(theme),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: type.textColor(theme),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          if (onDismiss != null)
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: onDismiss,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }
}

enum BannerType {
  info,
  warning,
  error,
  success;

  IconData get icon => switch (this) {
        BannerType.info => Icons.info_outline,
        BannerType.warning => Icons.warning_amber_outlined,
        BannerType.error => Icons.error_outline,
        BannerType.success => Icons.check_circle_outline,
      };

  Color backgroundColor(ThemeData theme) => switch (this) {
        BannerType.info => theme.colorScheme.primaryContainer.withOpacity(0.3),
        BannerType.warning => Colors.orange.withOpacity(0.1),
        BannerType.error => theme.colorScheme.errorContainer.withOpacity(0.3),
        BannerType.success => Colors.green.withOpacity(0.1),
      };

  Color borderColor(ThemeData theme) => switch (this) {
        BannerType.info => theme.colorScheme.primary.withOpacity(0.3),
        BannerType.warning => Colors.orange.withOpacity(0.3),
        BannerType.error => theme.colorScheme.error.withOpacity(0.3),
        BannerType.success => Colors.green.withOpacity(0.3),
      };

  Color iconColor(ThemeData theme) => switch (this) {
        BannerType.info => theme.colorScheme.primary,
        BannerType.warning => Colors.orange.shade700,
        BannerType.error => theme.colorScheme.error,
        BannerType.success => Colors.green.shade700,
      };

  Color textColor(ThemeData theme) => switch (this) {
        BannerType.info => theme.colorScheme.onSurface,
        BannerType.warning => Colors.orange.shade900,
        BannerType.error => theme.colorScheme.onErrorContainer,
        BannerType.success => Colors.green.shade900,
      };
}

/// Stat card for displaying metrics.
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final IconData? icon;
  final Color? color;
  final Widget? chart;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.subValue,
    this.icon,
    this.color,
    this.chart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PocketPalCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null)
                Icon(
                  icon,
                  size: 16,
                  color: color ?? theme.colorScheme.outline,
                ),
              if (icon != null) const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subValue != null)
            Text(
              subValue!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          if (chart != null) ...[
            const SizedBox(height: 8),
            chart!,
          ],
        ],
      ),
    );
  }
}
