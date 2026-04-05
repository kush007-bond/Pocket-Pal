import 'package:pocket_pal/domain/entities/ai_model.dart';

/// Repository interface for AI model operations.
abstract class ModelRepository {
  /// Get all available models from the catalog.
  Future<List<AIModel>> getAvailableModels();

  /// Get all downloaded models.
  Future<List<AIModel>> getDownloadedModels();

  /// Get a specific model by ID.
  Future<AIModel?> getModelById(String id);

  /// Download a model.
  ///
  /// Returns a stream of download progress (0.0 to 1.0).
  Stream<double> downloadModel(AIModel model);

  /// Pause an ongoing download.
  Future<void> pauseDownload(String modelId);

  /// Resume a paused download.
  Future<void> resumeDownload(String modelId);

  /// Cancel an ongoing download.
  Future<void> cancelDownload(String modelId);

  /// Delete a downloaded model.
  Future<void> deleteModel(String modelId);

  /// Verify model integrity using checksum.
  Future<bool> verifyModelIntegrity(AIModel model);

  /// Get the local path of a downloaded model.
  Future<String?> getModelLocalPath(String modelId);

  /// Update local model metadata.
  Future<void> updateModelMetadata(AIModel model);

  /// Refresh the model catalog from remote.
  Future<void> refreshCatalog();

  /// Search models by query.
  Future<List<AIModel>> searchModels(String query);
}
