import 'package:flutter/material.dart';

import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/use_cases/device/check_model_compatibility.dart';

/// Dialog warning about compatibility issues before download.
class HFCompatibilityDialog extends StatelessWidget {
  const HFCompatibilityDialog({
    super.key,
    required this.file,
    required this.compatibility,
  });

  final HuggingFaceModelFile file;
  final CompatibilityResult compatibility;

  /// Show the dialog and return whether user wants to proceed.
  static Future<bool?> show(
    BuildContext context, {
    required HuggingFaceModelFile file,
    required CompatibilityResult compatibility,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) =>
          HFCompatibilityDialog(file: file, compatibility: compatibility),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isIncompatible =
        compatibility.level == CompatibilityLevel.incompatible;

    return AlertDialog(
      icon: Icon(
        isIncompatible ? Icons.error : Icons.warning_amber,
        size: 48,
        color: isIncompatible ? Colors.red : Colors.orange,
      ),
      title: Text(isIncompatible ? 'Model Too Large' : 'Compatibility Warning'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main message
          Text(compatibility.message, style: theme.textTheme.bodyMedium),

          // Warnings list
          if (compatibility.warnings.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...compatibility.warnings.map(
              (warning) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        warning,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // File info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.filename,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${file.sizeFormatted} • ~${file.ramFormatted} RAM',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (!isIncompatible) ...[
            const SizedBox(height: 16),
            Text(
              'The model may run slower or cause app crashes. Do you want to continue?',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        if (!isIncompatible)
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Download Anyway'),
          ),
      ],
    );
  }
}
