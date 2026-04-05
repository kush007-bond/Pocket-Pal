/// Application-wide constants.
class AppConstants {
  AppConstants._();

  /// Animation durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  /// Debounce durations
  static const Duration debounceShort = Duration(milliseconds: 300);
  static const Duration debounceMedium = Duration(milliseconds: 500);
  static const Duration debounceLong = Duration(milliseconds: 1000);

  /// Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  /// Chat settings
  static const int maxMessageLength = 10000;
  static const int typingIndicatorDelayMs = 100;

  /// Vision agent
  static const double floatingButtonSize = 56.0;
  static const double overlayOpacity = 0.9;

  /// Model file extensions
  static const List<String> supportedModelExtensions = [
    '.gguf',
    '.onnx',
    '.tflite',
    '.mlmodel',
  ];

  /// Image processing
  static const int maxImageDimension = 1024;
  static const int imageCompressionQuality = 85;
}
