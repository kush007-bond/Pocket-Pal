import 'package:flutter/material.dart';

import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/use_cases/device/check_model_compatibility.dart';

/// Swiss Minimalist list item for a GGUF file.
/// Features: Flat design, monospace filename, text-only download link.
class HFFileListItem extends StatelessWidget {
  const HFFileListItem({
    super.key,
    required this.file,
    required this.compatibility,
    required this.onDownload,
    this.isDownloading = false,
    this.downloadProgress,
  });

  final HuggingFaceModelFile file;
  final CompatibilityResult compatibility;
  final VoidCallback onDownload;
  final bool isDownloading;
  final double? downloadProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filename - monospace style
          Text(
            file.filename,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Stats row
          Row(
            children: [
              // Size
              Text(
                file.sizeFormatted,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(width: 16),
              // RAM
              Text(
                '~${file.ramFormatted} RAM',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
              const Spacer(),
              // Quantization label
              if (file.quantization != null)
                Text(
                  file.quantization!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Compatibility and download row
          Row(
            children: [
              // Compatibility indicator - text only
              _CompatibilityText(compatibility: compatibility),
              const Spacer(),
              // Download action
              if (isDownloading && downloadProgress != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 60,
                      child: LinearProgressIndicator(
                        value: downloadProgress,
                        minHeight: 2,
                        backgroundColor: colorScheme.outlineVariant,
                        valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${(downloadProgress! * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                )
              else
                // Swiss Minimalist: underlined text link
                GestureDetector(
                  onTap: compatibility.isIncompatible ? null : onDownload,
                  child: Text(
                    'Download',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: compatibility.isIncompatible
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: compatibility.isIncompatible
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Swiss Minimalist compatibility indicator - text only.
class _CompatibilityText extends StatelessWidget {
  const _CompatibilityText({required this.compatibility});

  final CompatibilityResult compatibility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final (color, text) = switch (compatibility.level) {
      CompatibilityLevel.compatible => (colorScheme.onSurface, '✓ Compatible'),
      CompatibilityLevel.warning => (Colors.orange, '! Warning'),
      CompatibilityLevel.incompatible => (Colors.red, '✕ Too Large'),
    };

    return Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
