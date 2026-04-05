import 'package:dio/dio.dart';

import 'package:pocket_pal/infrastructure/dtos/huggingface/hf_model_dto.dart';
import 'package:pocket_pal/infrastructure/dtos/huggingface/hf_model_file_dto.dart';

/// Remote data source interface for HuggingFace API.
abstract class HuggingFaceRemoteDataSource {
  /// Search models with optional filters.
  ///
  /// [query] - Search query string
  /// [author] - Filter by author/organization
  /// [task] - Filter by pipeline task (e.g., "text-generation")
  /// [sort] - Sort order (downloads, likes, trendingScore, lastModified)
  /// [limit] - Max number of results (default 20, max 100)
  Future<List<HFModelDto>> searchModels({
    String? query,
    String? author,
    String? task,
    String sort = 'trendingScore',
    int limit = 20,
  });

  /// Get detailed model information.
  Future<HFModelDto> getModelDetails(String modelId);

  /// Get list of files in a model repository.
  /// Filters to only return GGUF files.
  Future<List<HFModelFileDto>> getModelFiles(String modelId);

  /// Stream download a model file.
  ///
  /// Returns a stream of download progress (0.0 to 1.0).
  Stream<double> downloadFile({
    required String modelId,
    required String filename,
    required String savePath,
    CancelToken? cancelToken,
  });
}
