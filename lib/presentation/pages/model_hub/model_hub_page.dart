import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/application/providers/huggingface_providers.dart';
import 'package:pocket_pal/application/state/huggingface_state.dart';
import 'package:pocket_pal/core/constants/curated_models.dart';
import 'package:pocket_pal/presentation/pages/huggingface/huggingface_browser_page.dart';

/// Swiss Minimalist Model Hub page.
class ModelHubPage extends ConsumerStatefulWidget {
  const ModelHubPage({super.key, this.selectedModelId});

  final String? selectedModelId;

  @override
  ConsumerState<ModelHubPage> createState() => _ModelHubPageState();
}

class _ModelHubPageState extends ConsumerState<ModelHubPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Model Hub',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colorScheme.onSurface,
          labelColor: colorScheme.onSurface,
          unselectedLabelColor: colorScheme.onSurfaceVariant,
          indicatorWeight: 2,
          tabs: const [
            Tab(text: 'Downloaded'),
            Tab(text: 'Available'),
            Tab(text: 'Browse HF'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _DownloadedModelsTab(),
          _AvailableModelsTab(),
          HuggingFaceBrowserPage(),
        ],
      ),
    );
  }
}

/// Swiss Minimalist downloaded models tab.
class _DownloadedModelsTab extends ConsumerStatefulWidget {
  const _DownloadedModelsTab();

  @override
  ConsumerState<_DownloadedModelsTab> createState() =>
      _DownloadedModelsTabState();
}

class _DownloadedModelsTabState extends ConsumerState<_DownloadedModelsTab> {
  Future<List<DownloadedModelInfo>>? _modelsFuture;

  @override
  void initState() {
    super.initState();
    _refreshModels();
  }

  void _refreshModels() {
    setState(() {
      _modelsFuture = ref
          .read(huggingFaceStateProvider.notifier)
          .getDownloadedModels();
    });
  }

  Future<void> _deleteModel(DownloadedModelInfo model) async {
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Model',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text('Delete "${model.filename}"?\n\nThis cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await ref
          .read(huggingFaceStateProvider.notifier)
          .deleteDownloadedModel(model.filePath);
      if (success) {
        _refreshModels();
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Deleted ${model.filename}')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(huggingFaceStateProvider);

    return RefreshIndicator(
      onRefresh: () async => _refreshModels(),
      child: FutureBuilder<List<DownloadedModelInfo>>(
        future: _modelsFuture,
        builder: (context, snapshot) {
          final activeDownloads = state.activeDownloadsList;

          if (snapshot.connectionState == ConnectionState.waiting &&
              activeDownloads.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final downloadedModels = snapshot.data ?? [];
          final hasContent =
              activeDownloads.isNotEmpty || downloadedModels.isNotEmpty;

          if (!hasContent) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  height: 400,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'No models downloaded',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Download from Available or Browse HF',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Active downloads section
              if (activeDownloads.isNotEmpty) ...[
                Text(
                  'DOWNLOADING',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                ...activeDownloads.map(
                  (download) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outline, width: 1),
                    ),
                    child: Row(
                      children: [
                        // Progress
                        SizedBox(
                          width: 48,
                          child: Text(
                            '${(download.progress * 100).toInt()}%',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Filename
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                download.filename,
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              LinearProgressIndicator(
                                value: download.progress,
                                minHeight: 2,
                                backgroundColor: colorScheme.outlineVariant,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Cancel
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(huggingFaceStateProvider.notifier)
                                .cancelDownload(download.filename);
                          },
                          child: Text(
                            'Cancel',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.error,
                              decoration: TextDecoration.underline,
                              decorationColor: colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Downloaded models section
              if (downloadedModels.isNotEmpty) ...[
                Text(
                  'DOWNLOADED',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                ...downloadedModels.map(
                  (model) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outline, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.smart_toy,
                          size: 24,
                          color: colorScheme.onSurface,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                model.filename,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                model.sizeFormatted,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _deleteModel(model),
                          child: Text(
                            'Delete',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.error,
                              decoration: TextDecoration.underline,
                              decorationColor: colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Swiss Minimalist available models tab.
class _AvailableModelsTab extends ConsumerWidget {
  const _AvailableModelsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Info text - minimal
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            border: Border.all(color: colorScheme.outline, width: 1),
          ),
          child: Text(
            'Curated models tested for mobile devices',
            style: theme.textTheme.bodyMedium,
          ),
        ),

        // Category sections
        for (final category in CuratedModelCategory.values) ...[
          _CategorySection(
            category: category,
            models: getCuratedByCategory(category),
          ),
          const SizedBox(height: 32),
        ],
      ],
    );
  }
}

/// Swiss Minimalist category section.
class _CategorySection extends ConsumerWidget {
  const _CategorySection({required this.category, required this.models});

  final CuratedModelCategory category;
  final List<CuratedModel> models;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (models.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header - typography only
        Row(
          children: [
            Text(
              category.displayName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              category.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Model cards
        ...models.map((model) => _CuratedModelCard(model: model)),
      ],
    );
  }
}

/// Swiss Minimalist curated model card.
class _CuratedModelCard extends ConsumerWidget {
  const _CuratedModelCard({required this.model});

  final CuratedModel model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(huggingFaceStateProvider);
    final isDownloading = state.isModelDownloading(model.modelId);
    final progress = state.getModelProgress(model.modelId);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      model.parameterCount,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              // Download action
              if (isDownloading)
                Text(
                  '${(progress * 100).toInt()}%',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                GestureDetector(
                  onTap: () => _startDownload(ref),
                  child: Text(
                    'Download',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Description
          Text(
            model.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 8),

          // Recommended file
          Text(
            model.recommendedFile,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startDownload(WidgetRef ref) async {
    final notifier = ref.read(huggingFaceStateProvider.notifier);

    try {
      final repository = ref.read(huggingFaceRepositoryProvider);
      final files = await repository.getModelFiles(model.modelId);

      final targetFile = files.firstWhere(
        (f) => f.filename == model.recommendedFile,
        orElse: () => files.first,
      );

      final models = await repository.searchModels(
        query: model.modelId,
        limit: 1,
      );

      if (models.isNotEmpty) {
        notifier.downloadModel(models.first, targetFile);
      }
    } catch (e) {
      debugPrint('Download error: $e');
    }
  }
}
