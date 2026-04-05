/// App-wide configuration settings for Pocket Pal.
///
/// Contains constants for model size limits, safety margins,
/// and other application-wide settings.
class AppConfig {
  AppConfig._();

  /// App information
  static const String appName = 'Pocket Pal';
  static const String appVersion = '1.0.0';

  /// Memory safety margin in MB
  static const int memorySafetyMarginMb = 500;

  /// Maximum model size limits by device tier (in billions of parameters)
  static const int maxParamsEntryTier = 1;
  static const int maxParamsMidTier = 3;
  static const int maxParamsHighTier = 7;
  static const int maxParamsUltraTier = 13;

  /// Performance targets
  static const int maxModelLoadTimeSeconds = 10;
  static const int maxFirstTokenLatencySeconds = 2;
  static const int maxScreenCaptureToResponseSeconds = 5;

  /// Thermal management thresholds
  static const double thermalWarningThreshold = 40.0;
  static const double thermalCriticalThreshold = 45.0;

  /// Download settings
  static const int downloadChunkSize = 1024 * 1024; // 1MB chunks
  static const int maxConcurrentDownloads = 1;

  /// Context window defaults
  static const int defaultContextLength = 4096;
  static const int maxContextLength = 8192;
}
