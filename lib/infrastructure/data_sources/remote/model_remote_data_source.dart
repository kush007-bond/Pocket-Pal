import 'package:dio/dio.dart';

import 'package:pocket_pal/core/config/environment.dart';
import 'package:pocket_pal/core/constants/api_endpoints.dart';
import 'package:pocket_pal/core/errors/exceptions.dart';
import 'package:pocket_pal/core/utils/logger.dart';

/// Remote data source for model catalog operations.
abstract class ModelRemoteDataSource {
  /// Fetch the model catalog from the server.
  Future<List<Map<String, dynamic>>> fetchModelCatalog();

  /// Get model details by ID.
  Future<Map<String, dynamic>> fetchModelDetails(String modelId);

  /// Download a model file.
  ///
  /// Returns a stream of download progress (0.0 to 1.0).
  Stream<double> downloadModel({
    required String modelId,
    required String downloadUrl,
    required String savePath,
    CancelToken? cancelToken,
  });

  /// Fetch the checksum for model verification.
  Future<String> fetchModelChecksum(String modelId);

  /// Check for catalog updates.
  Future<String> getLatestCatalogVersion();
}

/// Implementation of ModelRemoteDataSource using Dio.
class ModelRemoteDataSourceImpl implements ModelRemoteDataSource {
  ModelRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  String get _baseUrl => EnvironmentConfig.modelCatalogBaseUrl;

  @override
  Future<List<Map<String, dynamic>>> fetchModelCatalog() async {
    try {
      AppLogger.d(
        'Fetching model catalog from $_baseUrl${ApiEndpoints.modelCatalog}',
      );

      final response = await _dio.get('$_baseUrl${ApiEndpoints.modelCatalog}');

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }

      throw NetworkException(
        'Failed to fetch model catalog: ${response.statusCode}',
      );
    } on DioException catch (e) {
      AppLogger.e('Network error fetching catalog', e);
      throw NetworkException(e.message ?? 'Network error');
    } catch (e) {
      AppLogger.e('Error fetching catalog', e);
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> fetchModelDetails(String modelId) async {
    try {
      final endpoint = ApiEndpoints.withParams(ApiEndpoints.modelDetails, {
        'id': modelId,
      });

      final response = await _dio.get('$_baseUrl$endpoint');

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }

      throw NetworkException(
        'Failed to fetch model details: ${response.statusCode}',
      );
    } on DioException catch (e) {
      throw NetworkException(e.message ?? 'Network error');
    }
  }

  @override
  Stream<double> downloadModel({
    required String modelId,
    required String downloadUrl,
    required String savePath,
    CancelToken? cancelToken,
  }) async* {
    try {
      AppLogger.i('Starting download: $downloadUrl -> $savePath');

      // ignore: unused_local_variable
      final _ = await _dio.download(
        downloadUrl,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          // Progress is handled via the stream below
        },
        options: Options(responseType: ResponseType.stream),
      );

      // For now, yield complete since Dio's download handles progress internally
      // TODO: Implement proper progress streaming
      yield 1.0;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        AppLogger.i('Download cancelled');
        return;
      }
      throw ModelDownloadException(e.message ?? 'Download failed');
    }
  }

  @override
  Future<String> fetchModelChecksum(String modelId) async {
    try {
      final endpoint = ApiEndpoints.withParams(ApiEndpoints.modelChecksum, {
        'id': modelId,
      });

      final response = await _dio.get('$_baseUrl$endpoint');

      if (response.statusCode == 200) {
        return response.data['checksum'] as String;
      }

      throw NetworkException('Failed to fetch checksum');
    } on DioException catch (e) {
      throw NetworkException(e.message ?? 'Network error');
    }
  }

  @override
  Future<String> getLatestCatalogVersion() async {
    try {
      final response = await _dio.get(
        '$_baseUrl${ApiEndpoints.catalogVersion}',
      );

      if (response.statusCode == 200) {
        return response.data['version'] as String;
      }

      throw NetworkException('Failed to get catalog version');
    } on DioException catch (e) {
      throw NetworkException(e.message ?? 'Network error');
    }
  }
}
