import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/application/notifiers/huggingface_notifier.dart';
import 'package:pocket_pal/application/state/huggingface_state.dart';
import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';
import 'package:pocket_pal/domain/repositories/huggingface_repository.dart';
import 'package:pocket_pal/domain/use_cases/huggingface/check_hf_model_compatibility.dart';
import 'package:pocket_pal/infrastructure/data_sources/remote/huggingface_remote_data_source.dart';
import 'package:pocket_pal/infrastructure/data_sources/remote/huggingface_remote_data_source_impl.dart';
import 'package:pocket_pal/infrastructure/repositories/huggingface_repository_impl.dart';
import 'package:pocket_pal/application/providers/device_providers.dart';

/// Provider for HuggingFace remote data source.
final huggingFaceRemoteDataSourceProvider =
    Provider<HuggingFaceRemoteDataSource>((ref) {
      return HuggingFaceRemoteDataSourceImpl();
    });

/// Provider for HuggingFace repository.
final huggingFaceRepositoryProvider = Provider<HuggingFaceRepository>((ref) {
  return HuggingFaceRepositoryImpl(
    remoteDataSource: ref.watch(huggingFaceRemoteDataSourceProvider),
  );
});

/// Provider for compatibility check use case.
final checkHFCompatibilityProvider = Provider<CheckHFModelCompatibilityUseCase>(
  (ref) {
    return CheckHFModelCompatibilityUseCase(
      ref.watch(deviceRepositoryProvider),
    );
  },
);

/// Main state provider for HuggingFace browsing.
final huggingFaceStateProvider =
    StateNotifierProvider<HuggingFaceNotifier, HuggingFaceState>((ref) {
      return HuggingFaceNotifier(
        repository: ref.watch(huggingFaceRepositoryProvider),
        checkCompatibility: ref.watch(checkHFCompatibilityProvider),
      );
    });

/// Provider for trending models (auto-fetched).
final trendingHFModelsProvider = FutureProvider<List<HuggingFaceModel>>((
  ref,
) async {
  final repository = ref.watch(huggingFaceRepositoryProvider);
  return repository.searchModels(sort: HFSortOrder.trending, limit: 20);
});

/// Provider for searching models (family provider with query).
final searchHFModelsProvider =
    FutureProvider.family<List<HuggingFaceModel>, String>((ref, query) async {
      final repository = ref.watch(huggingFaceRepositoryProvider);
      return repository.searchModels(
        query: query,
        sort: HFSortOrder.trending,
        limit: 30,
      );
    });

/// Provider for currently selected model.
final selectedHFModelProvider = Provider<HuggingFaceModel?>((ref) {
  return ref.watch(huggingFaceStateProvider).selectedModel;
});

/// Provider for download progress.
final hfDownloadProgressProvider = Provider<Map<String, double>>((ref) {
  return ref.watch(huggingFaceStateProvider).downloadProgress;
});
