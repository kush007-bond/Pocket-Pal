/// Environment configuration for different build modes.
enum Environment { development, staging, production }

/// Environment-specific settings.
class EnvironmentConfig {
  EnvironmentConfig._();

  static Environment _currentEnvironment = Environment.development;

  static Environment get current => _currentEnvironment;

  static void setEnvironment(Environment env) {
    _currentEnvironment = env;
  }

  static bool get isDevelopment =>
      _currentEnvironment == Environment.development;
  static bool get isStaging => _currentEnvironment == Environment.staging;
  static bool get isProduction => _currentEnvironment == Environment.production;

  /// Enable verbose logging in development
  static bool get enableLogging => !isProduction;

  /// Enable performance monitoring
  static bool get enablePerformanceMonitoring => !isProduction;

  /// Model catalog base URL
  static String get modelCatalogBaseUrl {
    switch (_currentEnvironment) {
      case Environment.development:
        return 'https://dev-models.pocketpal.app';
      case Environment.staging:
        return 'https://staging-models.pocketpal.app';
      case Environment.production:
        return 'https://models.pocketpal.app';
    }
  }
}
