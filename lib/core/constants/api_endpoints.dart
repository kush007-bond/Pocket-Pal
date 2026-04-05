/// API endpoints for model catalog and downloads.
class ApiEndpoints {
  ApiEndpoints._();

  /// Model catalog endpoints
  static const String modelCatalog = '/api/v1/models';
  static const String modelDetails = '/api/v1/models/{id}';
  static const String modelCategories = '/api/v1/categories';

  /// Model download
  static const String modelDownload = '/api/v1/models/{id}/download';
  static const String modelChecksum = '/api/v1/models/{id}/checksum';

  /// App metadata
  static const String appVersion = '/api/v1/app/version';
  static const String catalogVersion = '/api/v1/catalog/version';

  /// Helper to replace path parameters
  static String withParams(String endpoint, Map<String, String> params) {
    String result = endpoint;
    params.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }
}
