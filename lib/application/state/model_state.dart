import 'package:pocket_pal/domain/entities/ai_model.dart';
import 'package:pocket_pal/domain/enums/download_status.dart';

/// State for model operations.
class ModelState {
  const ModelState({
    this.models = const [],
    this.downloadedModels = const [],
    this.isLoading = false,
    this.error,
    this.activeModelId,
    this.loadingModelId,
    this.downloadProgress = const {},
  });

  /// All available models.
  final List<AIModel> models;

  /// Downloaded models only.
  final List<AIModel> downloadedModels;

  /// Whether models are being loaded.
  final bool isLoading;

  /// Error message if any.
  final String? error;

  /// Currently active/loaded model ID.
  final String? activeModelId;

  /// Model currently being loaded.
  final String? loadingModelId;

  /// Download progress by model ID (0.0 to 1.0).
  final Map<String, double> downloadProgress;

  /// Get active model.
  AIModel? get activeModel => activeModelId != null
      ? models.where((m) => m.id == activeModelId).firstOrNull
      : null;

  /// Check if a model is being downloaded.
  bool isDownloading(String modelId) {
    final model = models.where((m) => m.id == modelId).firstOrNull;
    return model?.status == DownloadStatus.downloading;
  }

  /// Create a copy with updated fields.
  ModelState copyWith({
    List<AIModel>? models,
    List<AIModel>? downloadedModels,
    bool? isLoading,
    String? error,
    String? activeModelId,
    String? loadingModelId,
    Map<String, double>? downloadProgress,
  }) {
    return ModelState(
      models: models ?? this.models,
      downloadedModels: downloadedModels ?? this.downloadedModels,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      activeModelId: activeModelId ?? this.activeModelId,
      loadingModelId: loadingModelId ?? this.loadingModelId,
      downloadProgress: downloadProgress ?? this.downloadProgress,
    );
  }

  /// Initial state.
  static const initial = ModelState();
}
