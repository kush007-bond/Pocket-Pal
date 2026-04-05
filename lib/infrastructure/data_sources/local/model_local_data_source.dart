import 'package:pocket_pal/domain/entities/ai_model.dart';
import 'package:pocket_pal/domain/enums/download_status.dart';

/// Local data source for AI model operations.
abstract class ModelLocalDataSource {
  /// Get all cached models.
  Future<List<AIModel>> getCachedModels();

  /// Get a specific model by ID.
  Future<AIModel?> getModelById(String id);

  /// Save models to local cache.
  Future<void> cacheModels(List<AIModel> models);

  /// Update a single model.
  Future<void> updateModel(AIModel model);

  /// Delete a model from cache.
  Future<void> deleteModel(String id);

  /// Update model download status.
  Future<void> updateDownloadStatus(
    String modelId,
    DownloadStatus status, {
    double? progress,
    String? localPath,
  });

  /// Get last cache update time.
  Future<DateTime?> getLastCacheUpdate();

  /// Clear all cached models.
  Future<void> clearCache();
}

/// Implementation of ModelLocalDataSource using Isar.
class ModelLocalDataSourceImpl implements ModelLocalDataSource {
  const ModelLocalDataSourceImpl();

  @override
  Future<List<AIModel>> getCachedModels() async {
    // TODO: Implement with Isar
    return [];
  }

  @override
  Future<AIModel?> getModelById(String id) async {
    // TODO: Implement with Isar
    return null;
  }

  @override
  Future<void> cacheModels(List<AIModel> models) async {
    // TODO: Implement with Isar
  }

  @override
  Future<void> updateModel(AIModel model) async {
    // TODO: Implement with Isar
  }

  @override
  Future<void> deleteModel(String id) async {
    // TODO: Implement with Isar
  }

  @override
  Future<void> updateDownloadStatus(
    String modelId,
    DownloadStatus status, {
    double? progress,
    String? localPath,
  }) async {
    // TODO: Implement with Isar
  }

  @override
  Future<DateTime?> getLastCacheUpdate() async {
    // TODO: Implement with Isar
    return null;
  }

  @override
  Future<void> clearCache() async {
    // TODO: Implement with Isar
  }
}
