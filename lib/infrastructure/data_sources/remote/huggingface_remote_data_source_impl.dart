import 'dart:async';

import 'package:dio/dio.dart';

import 'package:pocket_pal/core/errors/exceptions.dart';
import 'package:pocket_pal/core/utils/logger.dart';
import 'package:pocket_pal/infrastructure/data_sources/remote/huggingface_remote_data_source.dart';
import 'package:pocket_pal/infrastructure/dtos/huggingface/hf_model_dto.dart';
import 'package:pocket_pal/infrastructure/dtos/huggingface/hf_model_file_dto.dart';

/// Implementation of HuggingFaceRemoteDataSource using Dio.
class HuggingFaceRemoteDataSourceImpl implements HuggingFaceRemoteDataSource {
  HuggingFaceRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _baseUrl = 'https://huggingface.co/api';
  static const String _downloadBaseUrl = 'https://huggingface.co';

  @override
  Future<List<HFModelDto>> searchModels({
    String? query,
    String? author,
    String? task,
    String sort = 'trendingScore',
    int limit = 20,
  }) async {
    try {
      AppLogger.d('Searching HuggingFace models: query=$query, task=$task');

      final queryParams = <String, dynamic>{
        'limit': limit.clamp(1, 100),
        'sort': sort,
        'direction': '-1', // Descending
        'full': 'true', // Include all fields
      };

      if (query != null && query.isNotEmpty) {
        // Add GGUF to search to prioritize GGUF models
        queryParams['search'] = '$query gguf';
      } else {
        queryParams['search'] = 'gguf';
      }

      if (author != null && author.isNotEmpty) {
        queryParams['author'] = author;
      }

      if (task != null && task.isNotEmpty) {
        queryParams['filter'] = task;
      }

      final response = await _dio.get(
        '$_baseUrl/models',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data
            .map((json) => HFModelDto.fromJson(json as Map<String, dynamic>))
            .where((model) => model.hasGGUF) // Only models with GGUF files
            .toList();
      }

      throw NetworkException('Failed to search models: ${response.statusCode}');
    } on DioException catch (e) {
      AppLogger.e('Network error searching HF models', e);
      throw NetworkException(e.message ?? 'Network error');
    } catch (e) {
      AppLogger.e('Error searching HF models', e);
      rethrow;
    }
  }

  @override
  Future<HFModelDto> getModelDetails(String modelId) async {
    try {
      AppLogger.d('Getting HuggingFace model details: $modelId');

      final response = await _dio.get('$_baseUrl/models/$modelId');

      if (response.statusCode == 200) {
        return HFModelDto.fromJson(response.data as Map<String, dynamic>);
      }

      throw NetworkException(
        'Failed to get model details: ${response.statusCode}',
      );
    } on DioException catch (e) {
      AppLogger.e('Network error getting model details', e);
      throw NetworkException(e.message ?? 'Network error');
    }
  }

  @override
  Future<List<HFModelFileDto>> getModelFiles(String modelId) async {
    try {
      AppLogger.d('Getting HuggingFace model files: $modelId');

      final response = await _dio.get('$_baseUrl/models/$modelId/tree/main');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data
            .map(
              (json) => HFModelFileDto.fromJson(json as Map<String, dynamic>),
            )
            .where((file) => file.isGGUF) // Only GGUF files
            .toList()
          ..sort(
            (a, b) => a.actualSize.compareTo(b.actualSize),
          ); // Sort by size
      }

      throw NetworkException(
        'Failed to get model files: ${response.statusCode}',
      );
    } on DioException catch (e) {
      AppLogger.e('Network error getting model files', e);
      throw NetworkException(e.message ?? 'Network error');
    }
  }

  @override
  Stream<double> downloadFile({
    required String modelId,
    required String filename,
    required String savePath,
    CancelToken? cancelToken,
  }) async* {
    final controller = StreamController<double>();

    try {
      final downloadUrl = '$_downloadBaseUrl/$modelId/resolve/main/$filename';
      AppLogger.i('Starting HF download: $downloadUrl -> $savePath');

      // Start download with progress tracking
      final downloadFuture = _dio.download(
        downloadUrl,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final progress = received / total;
            if (!controller.isClosed) {
              controller.add(progress);
            }
          }
        },
        options: Options(
          followRedirects: true,
          receiveTimeout: const Duration(
            hours: 2,
          ), // Long timeout for large files
        ),
      );

      // Yield progress from the controller
      yield* controller.stream;

      // Wait for download to complete
      await downloadFuture;

      // Ensure we yield 1.0 at the end
      yield 1.0;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        AppLogger.i('Download cancelled: $filename');
        return;
      }
      AppLogger.e('Download error', e);
      throw ModelDownloadException(e.message ?? 'Download failed');
    } finally {
      await controller.close();
    }
  }
}
