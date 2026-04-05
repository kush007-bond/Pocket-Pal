import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/application/providers/huggingface_providers.dart';
import 'package:pocket_pal/presentation/widgets/huggingface/hf_filter_chips.dart';
import 'package:pocket_pal/presentation/widgets/huggingface/hf_model_card.dart';
import 'package:pocket_pal/presentation/widgets/huggingface/hf_model_detail_sheet.dart';
import 'package:pocket_pal/presentation/widgets/huggingface/hf_search_bar.dart';

/// Swiss Minimalist page for browsing HuggingFace models.
/// Features: Large title, typography-first hierarchy, generous whitespace.
class HuggingFaceBrowserPage extends ConsumerStatefulWidget {
  const HuggingFaceBrowserPage({super.key});

  @override
  ConsumerState<HuggingFaceBrowserPage> createState() =>
      _HuggingFaceBrowserPageState();
}

class _HuggingFaceBrowserPageState
    extends ConsumerState<HuggingFaceBrowserPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(huggingFaceStateProvider.notifier).loadTrending();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(huggingFaceStateProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(huggingFaceStateProvider.notifier).loadTrending();
        },
        child: CustomScrollView(
          slivers: [
            // Large title header - Swiss Minimalist style
            SliverAppBar(
              pinned: true,
              expandedHeight: 120,
              backgroundColor: colorScheme.surface,
              surfaceTintColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
                title: Text(
                  'Models',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: HFSearchBar(
                  initialQuery: state.searchQuery,
                  onSearch: (query) {
                    ref
                        .read(huggingFaceStateProvider.notifier)
                        .searchModels(query: query.isEmpty ? null : query);
                  },
                ),
              ),
            ),

            // Filter chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: HFFilterChips(
                  selectedTask: state.selectedTask,
                  onTaskSelected: (task) {
                    ref
                        .read(huggingFaceStateProvider.notifier)
                        .setTaskFilter(task);
                  },
                ),
              ),
            ),

            // Results count and sort
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      state.models.isEmpty
                          ? 'No models found'
                          : '${state.models.length} models',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    HFSortDropdown(
                      sortOrder: state.sortOrder,
                      onSortChanged: (order) {
                        ref
                            .read(huggingFaceStateProvider.notifier)
                            .setSortOrder(order);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Spacer
            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Error message - flat, minimal
            if (state.error != null)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: colorScheme.error, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: colorScheme.error),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          state.error!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: colorScheme.error),
                        onPressed: () {
                          ref
                              .read(huggingFaceStateProvider.notifier)
                              .clearError();
                        },
                      ),
                    ],
                  ),
                ),
              ),

            // Loading indicator
            if (state.isLoading)
              SliverFillRemaining(
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              )
            // Empty state - minimal
            else if (state.models.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'No models found',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try a different search or filter',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            // Model list
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final model = state.models[index];
                  final isDownloading = state.isModelDownloading(model.modelId);
                  final progress = state.getModelProgress(model.modelId);

                  return HFModelCard(
                    model: model,
                    isDownloading: isDownloading,
                    downloadProgress: isDownloading ? progress : null,
                    onTap: () {
                      HFModelDetailSheet.show(context, model);
                    },
                  );
                }, childCount: state.models.length),
              ),

            // Bottom padding
            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        ),
      ),
    );
  }
}
