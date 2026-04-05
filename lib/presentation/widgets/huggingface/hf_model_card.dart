import 'package:flutter/material.dart';

import 'package:pocket_pal/domain/entities/huggingface_model.dart';

/// Swiss Minimalist card widget displaying a HuggingFace model.
/// Features: Zero elevation, no rounded corners, typography-first hierarchy.
class HFModelCard extends StatelessWidget {
  const HFModelCard({
    super.key,
    required this.model,
    required this.onTap,
    this.isDownloading = false,
    this.downloadProgress,
  });

  final HuggingFaceModel model;
  final VoidCallback onTap;
  final bool isDownloading;
  final double? downloadProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      color: colorScheme.surfaceContainerLowest,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: colorScheme.outlineVariant, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Name and Author
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Model name - Bold, prominent
                        Text(
                          model.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        // Author - Regular, subtle
                        Text(
                          model.author,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Task label - text only
                  if (model.task != null)
                    Text(
                      model.task!.displayName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),

              // Description
              if (model.description != null) ...[
                const SizedBox(height: 12),
                Text(
                  model.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 16),

              // Stats row - aligned right, monospace-style
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // GGUF label
                  if (model.hasGGUF)
                    Text(
                      'GGUF',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  if (model.hasGGUF) const SizedBox(width: 16),
                  // Downloads
                  Text(
                    '↓ ${model.downloadsFormatted}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: 'monospace',
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Likes
                  Text(
                    '♥ ${model.likesFormatted}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: 'monospace',
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),

              // Download progress indicator
              if (isDownloading && downloadProgress != null) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: downloadProgress,
                  minHeight: 2,
                  backgroundColor: colorScheme.outlineVariant,
                  valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${(downloadProgress! * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
