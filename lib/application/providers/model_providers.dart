import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/application/state/model_state.dart';
import 'package:pocket_pal/domain/entities/ai_model.dart';
import 'package:pocket_pal/domain/repositories/model_repository.dart';
import 'package:pocket_pal/infrastructure/data_sources/local/model_local_data_source.dart';
import 'package:pocket_pal/infrastructure/data_sources/remote/model_remote_data_source.dart';
import 'package:pocket_pal/infrastructure/repositories/model_repository_impl.dart';

/// Provider for model local data source.
final modelLocalDataSourceProvider = Provider<ModelLocalDataSource>((ref) {
  return const ModelLocalDataSourceImpl();
});

/// Provider for model remote data source.
final modelRemoteDataSourceProvider = Provider<ModelRemoteDataSource>((ref) {
  return ModelRemoteDataSourceImpl();
});

/// Provider for the model repository.
final modelRepositoryProvider = Provider<ModelRepository>((ref) {
  return ModelRepositoryImpl(
    localDataSource: ref.watch(modelLocalDataSourceProvider),
    remoteDataSource: ref.watch(modelRemoteDataSourceProvider),
  );
});

/// Provider for available models.
final availableModelsProvider = FutureProvider<List<AIModel>>((ref) async {
  final repository = ref.watch(modelRepositoryProvider);
  return repository.getAvailableModels();
});

/// Provider for downloaded models.
final downloadedModelsProvider = FutureProvider<List<AIModel>>((ref) async {
  final repository = ref.watch(modelRepositoryProvider);
  return repository.getDownloadedModels();
});

/// Provider for model state (stateful).
final modelStateProvider = StateNotifierProvider<ModelNotifier, ModelState>((
  ref,
) {
  return ModelNotifier(ref.watch(modelRepositoryProvider));
});

/// Model state notifier.
class ModelNotifier extends StateNotifier<ModelState> {
  ModelNotifier(this._repository) : super(ModelState.initial);

  final ModelRepository _repository;

  /// Load all models.
  Future<void> loadModels() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final models = await _repository.getAvailableModels();
      final downloaded = await _repository.getDownloadedModels();
      state = state.copyWith(
        models: models,
        downloadedModels: downloaded,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Download a model.
  Future<void> downloadModel(AIModel model) async {
    try {
      await for (final progress in _repository.downloadModel(model)) {
        state = state.copyWith(
          downloadProgress: {...state.downloadProgress, model.id: progress},
        );
      }
      await loadModels(); // Refresh list
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Delete a model.
  Future<void> deleteModel(String modelId) async {
    try {
      await _repository.deleteModel(modelId);
      await loadModels();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Set active model.
  void setActiveModel(String? modelId) {
    state = state.copyWith(activeModelId: modelId);
  }

  /// Clear error.
  void clearError() {
    state = state.copyWith(error: null);
  }
}
