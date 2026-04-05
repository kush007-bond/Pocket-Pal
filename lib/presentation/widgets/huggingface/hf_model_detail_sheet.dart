import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pocket_pal/application/providers/huggingface_providers.dart';
import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/use_cases/device/check_model_compatibility.dart';
import 'package:pocket_pal/presentation/widgets/huggingface/hf_compatibility_dialog.dart';
import 'package:pocket_pal/presentation/widgets/huggingface/hf_file_list_item.dart';

/// Bottom sheet showing HuggingFace model details and GGUF files.
class HFModelDetailSheet extends ConsumerStatefulWidget {
  const HFModelDetailSheet({super.key, required this.model});

  final HuggingFaceModel model;

  /// Show the detail sheet as a modal bottom sheet.
  static Future<void> show(BuildContext context, HuggingFaceModel model) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => HFModelDetailSheet(model: model),
    );
  }

  @override
  ConsumerState<HFModelDetailSheet> createState() => _HFModelDetailSheetState();
}

class _HFModelDetailSheetState extends ConsumerState<HFModelDetailSheet> {
  bool _isDescriptionExpanded = false;
  final Map<String, CompatibilityResult> _compatibilityCache = {};

  @override
  void initState() {
    super.initState();
    // Load model files
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(huggingFaceStateProvider.notifier).selectModel(widget.model);
    });
  }

  Future<CompatibilityResult> _getCompatibility(
    HuggingFaceModelFile file,
  ) async {
    if (_compatibilityCache.containsKey(file.filename)) {
      return _compatibilityCache[file.filename]!;
    }

    final result = await ref
        .read(huggingFaceStateProvider.notifier)
        .checkCompatibility(file);
    _compatibilityCache[file.filename] = result;
    return result;
  }

  void _handleDownload(
    HuggingFaceModelFile file,
    CompatibilityResult compatibility,
  ) async {
    // Show warning dialog if needed
    if (compatibility.level == CompatibilityLevel.warning) {
      final proceed = await HFCompatibilityDialog.show(
        context,
        file: file,
        compatibility: compatibility,
      );
      if (proceed != true) return;
    }

    // Start download
    ref
        .read(huggingFaceStateProvider.notifier)
        .downloadModel(widget.model, file);
  }

  Future<void> _openHuggingFacePage() async {
    final uri = Uri.parse(widget.model.hfUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(huggingFaceStateProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            // Swiss Minimalist: No rounded corners
          ),
          child: Column(
            children: [
              // Handle bar - minimal
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 32,
                  height: 2,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                ),
              ),

              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Header
                    _buildHeader(theme, colorScheme),
                    const SizedBox(height: 16),

                    // Description
                    if (widget.model.description != null)
                      _buildDescription(theme, colorScheme),

                    // Tags
                    if (widget.model.tags.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildTags(theme, colorScheme),
                    ],

                    const SizedBox(height: 24),

                    // GGUF Files section
                    Text(
                      'Available GGUF Files',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Files list
                    if (state.isLoadingFiles)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (state.selectedModelFiles?.isEmpty ?? true)
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'No GGUF files found',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      ...state.selectedModelFiles!.map((file) {
                        return FutureBuilder<CompatibilityResult>(
                          future: _getCompatibility(file),
                          builder: (context, snapshot) {
                            final compatibility =
                                snapshot.data ??
                                const CompatibilityResult(
                                  level: CompatibilityLevel.compatible,
                                  message: 'Checking...',
                                );

                            final isDownloading = state.isDownloading(
                              file.filename,
                            );
                            final progress = state.getProgress(file.filename);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: HFFileListItem(
                                file: file,
                                compatibility: compatibility,
                                onDownload: () =>
                                    _handleDownload(file, compatibility),
                                isDownloading: isDownloading,
                                downloadProgress: isDownloading
                                    ? progress
                                    : null,
                              ),
                            );
                          },
                        );
                      }),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Model icon - raw, no container
        Icon(
          widget.model.task?.icon ?? Icons.smart_toy_outlined,
          size: 32,
          color: colorScheme.onSurface,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.model.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: _openHuggingFacePage,
                child: Text(
                  'by ${widget.model.author}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.download,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.model.downloadsFormatted,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.favorite,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.model.likesFormatted,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        // Open in browser button
        IconButton(
          icon: const Icon(Icons.open_in_new),
          onPressed: _openHuggingFacePage,
          tooltip: 'Open on HuggingFace',
        ),
      ],
    );
  }

  Widget _buildDescription(ThemeData theme, ColorScheme colorScheme) {
    final description = widget.model.description!;
    final isLong = description.length > 200;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isDescriptionExpanded || !isLong
              ? description
              : '${description.substring(0, 200)}...',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        if (isLong)
          TextButton(
            onPressed: () {
              setState(() {
                _isDescriptionExpanded = !_isDescriptionExpanded;
              });
            },
            child: Text(_isDescriptionExpanded ? 'Show less' : 'Show more'),
          ),
      ],
    );
  }

  Widget _buildTags(ThemeData theme, ColorScheme colorScheme) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: widget.model.tags.take(10).map((tag) {
        // Swiss Minimalist: text-only tags
        return Text(
          tag,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        );
      }).toList(),
    );
  }
}
