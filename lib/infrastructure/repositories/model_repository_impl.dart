import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:pocket_pal/core/errors/exceptions.dart';
import 'package:pocket_pal/core/utils/logger.dart';
import 'package:pocket_pal/domain/entities/ai_model.dart';
import 'package:pocket_pal/domain/enums/download_status.dart';
import 'package:pocket_pal/domain/enums/model_format.dart';
import 'package:pocket_pal/domain/repositories/model_repository.dart';
import 'package:pocket_pal/infrastructure/data_sources/local/model_local_data_source.dart';
import 'package:pocket_pal/infrastructure/data_sources/remote/model_remote_data_source.dart';

/// Implementation of ModelRepository.
class ModelRepositoryImpl implements ModelRepository {
  const ModelRepositoryImpl({
    required ModelLocalDataSource localDataSource,
    required ModelRemoteDataSource remoteDataSource,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource;

  final ModelLocalDataSource _localDataSource;
  final ModelRemoteDataSource _remoteDataSource;

  @override
  Future<List<AIModel>> getAvailableModels() async {
    try {
      // Try to get from cache first
      final cached = await _localDataSource.getCachedModels();
      if (cached.isNotEmpty) {
        return cached;
      }

      // Fetch from remote
      await refreshCatalog();
      return _localDataSource.getCachedModels();
    } catch (e) {
      AppLogger.e('Error getting available models', e);
      // Return cached data if remote fails
      return _localDataSource.getCachedModels();
    }
  }

  @override
  Future<List<AIModel>> getDownloadedModels() async {
    final models = await _localDataSource.getCachedModels();
    return models.where((m) => m.status == DownloadStatus.downloaded).toList();
  }

  @override
  Future<AIModel?> getModelById(String id) async {
    return _localDataSource.getModelById(id);
  }

  @override
  Stream<double> downloadModel(AIModel model) async* {
    try {
      // Get download directory
      final dir = await getApplicationDocumentsDirectory();
      final modelsDir = Directory('${dir.path}/models');
      if (!await modelsDir.exists()) {
        await modelsDir.create(recursive: true);
      }

      final savePath =
          '${modelsDir.path}/${model.id}${model.format.fileExtension}';

      // Update status to downloading
      await _localDataSource.updateDownloadStatus(
        model.id,
        DownloadStatus.downloading,
        progress: 0.0,
      );

      // Download the model
      await for (final progress in _remoteDataSource.downloadModel(
        modelId: model.id,
        downloadUrl: model.downloadUrl,
        savePath: savePath,
      )) {
        await _localDataSource.updateDownloadStatus(
          model.id,
          DownloadStatus.downloading,
          progress: progress,
        );
        yield progress;
      }

      // Verify checksum
      final isValid = await verifyModelIntegrity(model);
      if (!isValid) {
        await File(savePath).delete();
        await _localDataSource.updateDownloadStatus(
          model.id,
          DownloadStatus.failed,
        );
        throw const ModelDownloadException('Checksum verification failed');
      }

      // Update status to downloaded
      await _localDataSource.updateDownloadStatus(
        model.id,
        DownloadStatus.downloaded,
        progress: 1.0,
        localPath: savePath,
      );
    } catch (e) {
      AppLogger.e('Error downloading model', e);
      await _localDataSource.updateDownloadStatus(
        model.id,
        DownloadStatus.failed,
      );
      rethrow;
    }
  }

  @override
  Future<void> pauseDownload(String modelId) async {
    await _localDataSource.updateDownloadStatus(modelId, DownloadStatus.paused);
  }

  @override
  Future<void> resumeDownload(String modelId) async {
    // TODO: Implement resume logic with Dio cancel token
  }

  @override
  Future<void> cancelDownload(String modelId) async {
    await _localDataSource.updateDownloadStatus(
      modelId,
      DownloadStatus.notDownloaded,
    );
  }

  @override
  Future<void> deleteModel(String modelId) async {
    final model = await _localDataSource.getModelById(modelId);
    if (model?.localPath != null) {
      final file = File(model!.localPath!);
      if (await file.exists()) {
        await file.delete();
      }
    }

    await _localDataSource.updateDownloadStatus(
      modelId,
      DownloadStatus.notDownloaded,
      localPath: null,
    );
  }

  @override
  Future<bool> verifyModelIntegrity(AIModel model) async {
    // TODO: Implement checksum verification
    return true;
  }

  @override
  Future<String?> getModelLocalPath(String modelId) async {
    final model = await _localDataSource.getModelById(modelId);
    return model?.localPath;
  }

  @override
  Future<void> updateModelMetadata(AIModel model) async {
    await _localDataSource.updateModel(model);
  }

  @override
  Future<void> refreshCatalog() async {
    try {
      // ignore: unused_local_variable
      final remoteModels = await _remoteDataSource.fetchModelCatalog();
      // TODO: Convert to AIModel entities and cache
      // await _localDataSource.cacheModels(models);
    } catch (e) {
      AppLogger.e('Error refreshing catalog', e);
      rethrow;
    }
  }

  @override
  Future<List<AIModel>> searchModels(String query) async {
    final models = await _localDataSource.getCachedModels();
    final lowerQuery = query.toLowerCase();
    return models.where((m) {
      return m.name.toLowerCase().contains(lowerQuery) ||
          m.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
