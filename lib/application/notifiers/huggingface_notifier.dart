import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'package:pocket_pal/application/state/huggingface_state.dart';
import 'package:pocket_pal/core/utils/logger.dart';
import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';
import 'package:pocket_pal/domain/repositories/huggingface_repository.dart';
import 'package:pocket_pal/domain/use_cases/device/check_model_compatibility.dart';
import 'package:pocket_pal/domain/use_cases/huggingface/check_hf_model_compatibility.dart';

/// State notifier for HuggingFace model browsing.
class HuggingFaceNotifier extends StateNotifier<HuggingFaceState> {
  HuggingFaceNotifier({
    required HuggingFaceRepository repository,
    required CheckHFModelCompatibilityUseCase checkCompatibility,
  }) : _repository = repository,
       _checkCompatibility = checkCompatibility,
       super(HuggingFaceState.initial);

  final HuggingFaceRepository _repository;
  final CheckHFModelCompatibilityUseCase _checkCompatibility;

  final Map<String, StreamSubscription<double>> _downloadSubscriptions = {};

  /// Load trending models.
  Future<void> loadTrending() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final models = await _repository.searchModels(
        sort: HFSortOrder.trending,
        limit: 30,
      );

      state = state.copyWith(models: models, isLoading: false);
    } catch (e) {
      AppLogger.e('Error loading trending models', e);
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load models: ${e.toString()}',
      );
    }
  }

  /// Search models with query.
  Future<void> searchModels({String? query}) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      searchQuery: query,
    );

    try {
      final models = await _repository.searchModels(
        query: query,
        task: state.selectedTask,
        sort: state.sortOrder,
        limit: 30,
      );

      state = state.copyWith(models: models, isLoading: false);
    } catch (e) {
      AppLogger.e('Error searching models', e);
      state = state.copyWith(
        isLoading: false,
        error: 'Search failed: ${e.toString()}',
      );
    }
  }

  /// Set task filter.
  void setTaskFilter(HFModelTask? task) {
    if (state.selectedTask == task) {
      state = state.copyWith(clearSelectedTask: true);
    } else {
      state = state.copyWith(selectedTask: task);
    }
    searchModels(query: state.searchQuery);
  }

  /// Set sort order.
  void setSortOrder(HFSortOrder order) {
    if (state.sortOrder != order) {
      state = state.copyWith(sortOrder: order);
      searchModels(query: state.searchQuery);
    }
  }

  /// Set size filter.
  void setSizeFilter(SizeFilter filter) {
    state = state.copyWith(sizeFilter: filter);
    // Note: Size filtering is done client-side on model files, not during search
  }

  /// Set RAM filter.
  void setRamFilter(RamFilter filter) {
    state = state.copyWith(ramFilter: filter);
    // Note: RAM filtering is done client-side on model files
  }

  /// Select a model and load its files.
  Future<void> selectModel(HuggingFaceModel model) async {
    state = state.copyWith(
      selectedModel: model,
      isLoadingFiles: true,
      clearSelectedModelFiles: true,
    );

    try {
      final files = await _repository.getModelFiles(model.modelId);
      state = state.copyWith(selectedModelFiles: files, isLoadingFiles: false);
    } catch (e) {
      AppLogger.e('Error loading model files', e);
      state = state.copyWith(
        isLoadingFiles: false,
        error: 'Failed to load model files',
      );
    }
  }

  /// Clear model selection.
  void clearSelection() {
    state = state.copyWith(
      clearSelectedModel: true,
      clearSelectedModelFiles: true,
    );
  }

  /// Check compatibility for a file.
  Future<CompatibilityResult> checkCompatibility(
    HuggingFaceModelFile file,
  ) async {
    return _checkCompatibility.call(file);
  }

  /// Start downloading a model file.
  Future<void> downloadModel(
    HuggingFaceModel model,
    HuggingFaceModelFile file,
  ) async {
    final filename = file.filename;
    final modelId = model.modelId;

    // Create download info
    final downloadInfo = DownloadInfo(
      modelId: modelId,
      modelName: model.name,
      filename: filename,
      totalBytes: file.sizeBytes ?? 0,
      progress: 0.0,
    );

    // Mark as downloading (keyed by filename for per-file tracking)
    state = state.copyWith(
      downloadingFiles: {...state.downloadingFiles, filename},
      downloadProgress: {...state.downloadProgress, filename: 0.0},
      activeDownloads: {...state.activeDownloads, filename: downloadInfo},
    );

    try {
      // Get save path
      final savePath = await _getSavePath(file);
      AppLogger.i('Downloading to: $savePath');

      // Start download stream (keyed by filename)
      _downloadSubscriptions[filename]?.cancel();
      _downloadSubscriptions[filename] = _repository
          .downloadModel(
            modelId: modelId,
            filename: file.filename,
            savePath: savePath,
          )
          .listen(
            (progress) {
              // Update progress (keyed by filename)
              final updatedInfo = state.activeDownloads[filename]?.copyWith(
                progress: progress,
              );

              state = state.copyWith(
                downloadProgress: {
                  ...state.downloadProgress,
                  filename: progress,
                },
                activeDownloads: updatedInfo != null
                    ? {...state.activeDownloads, filename: updatedInfo}
                    : state.activeDownloads,
              );
            },
            onDone: () {
              // Download complete (keyed by filename)
              final newDownloading = Set<String>.from(state.downloadingFiles)
                ..remove(filename);
              final newProgress = Map<String, double>.from(
                state.downloadProgress,
              )..remove(filename);
              final newActive = Map<String, DownloadInfo>.from(
                state.activeDownloads,
              )..remove(filename);

              state = state.copyWith(
                downloadingFiles: newDownloading,
                downloadProgress: newProgress,
                activeDownloads: newActive,
              );

              _downloadSubscriptions.remove(filename);
              AppLogger.i('Download complete: $filename');
            },
            onError: (e) {
              AppLogger.e('Download error', e);

              final newDownloading = Set<String>.from(state.downloadingFiles)
                ..remove(filename);
              final newProgress = Map<String, double>.from(
                state.downloadProgress,
              )..remove(filename);
              final newActive = Map<String, DownloadInfo>.from(
                state.activeDownloads,
              )..remove(filename);

              state = state.copyWith(
                downloadingFiles: newDownloading,
                downloadProgress: newProgress,
                activeDownloads: newActive,
                error: 'Download failed: ${e.toString()}',
              );

              _downloadSubscriptions.remove(filename);
            },
          );
    } catch (e) {
      AppLogger.e('Error starting download', e);

      final newDownloading = Set<String>.from(state.downloadingFiles)
        ..remove(filename);
      final newActive = Map<String, DownloadInfo>.from(state.activeDownloads)
        ..remove(filename);

      state = state.copyWith(
        downloadingFiles: newDownloading,
        activeDownloads: newActive,
        error: 'Failed to start download: ${e.toString()}',
      );
    }
  }

  /// Cancel an ongoing download.
  void cancelDownload(String filename) {
    // Get modelId from active downloads for repository cancel
    final downloadInfo = state.activeDownloads[filename];
    if (downloadInfo != null) {
      _repository.cancelDownload(downloadInfo.modelId);
    }
    _downloadSubscriptions[filename]?.cancel();
    _downloadSubscriptions.remove(filename);

    final newDownloading = Set<String>.from(state.downloadingFiles)
      ..remove(filename);
    final newProgress = Map<String, double>.from(state.downloadProgress)
      ..remove(filename);
    final newActive = Map<String, DownloadInfo>.from(state.activeDownloads)
      ..remove(filename);

    state = state.copyWith(
      downloadingFiles: newDownloading,
      downloadProgress: newProgress,
      activeDownloads: newActive,
    );
  }

  /// Clear error.
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Get save path for a file.
  Future<String> _getSavePath(HuggingFaceModelFile file) async {
    final dir = await _getModelsDirectory();
    return '$dir/${file.filename}';
  }

  /// Get the models directory, creating it if needed.
  Future<String> _getModelsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final modelsDir = Directory('${appDir.path}/models');

    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
      AppLogger.i('Created models directory: ${modelsDir.path}');
    }

    return modelsDir.path;
  }

  /// Get list of downloaded model files.
  Future<List<DownloadedModelInfo>> getDownloadedModels() async {
    try {
      final dir = await _getModelsDirectory();
      final modelsDir = Directory(dir);

      if (!await modelsDir.exists()) {
        return [];
      }

      final files = await modelsDir.list().toList();
      final ggufFiles = files
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.gguf'))
          .toList();

      final result = <DownloadedModelInfo>[];
      for (final file in ggufFiles) {
        final stat = await file.stat();
        result.add(
          DownloadedModelInfo(
            filename: file.path.split(Platform.pathSeparator).last,
            filePath: file.path,
            sizeBytes: stat.size,
            downloadedAt: stat.modified,
          ),
        );
      }

      // Sort by download date (newest first)
      result.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
      return result;
    } catch (e) {
      AppLogger.e('Error getting downloaded models', e);
      return [];
    }
  }

  /// Delete a downloaded model.
  Future<bool> deleteDownloadedModel(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        AppLogger.i('Deleted model: $filePath');
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.e('Error deleting model', e);
      return false;
    }
  }

  @override
  void dispose() {
    for (final sub in _downloadSubscriptions.values) {
      sub.cancel();
    }
    _downloadSubscriptions.clear();
    super.dispose();
  }
}
