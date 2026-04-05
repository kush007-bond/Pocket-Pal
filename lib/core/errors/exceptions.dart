/// Custom exception classes for Pocket Pal.

/// Base exception class for all app exceptions.
abstract class AppException implements Exception {
  const AppException(this.message, [this.stackTrace]);

  final String message;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// Exception thrown when a network operation fails.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Network error occurred',
    super.stackTrace,
  ]);
}

/// Exception thrown when local storage operations fail.
class StorageException extends AppException {
  const StorageException([
    super.message = 'Storage error occurred',
    super.stackTrace,
  ]);
}

/// Exception thrown when model operations fail.
class ModelException extends AppException {
  const ModelException([
    super.message = 'Model error occurred',
    super.stackTrace,
  ]);
}

/// Exception thrown when model loading fails.
class ModelLoadException extends ModelException {
  const ModelLoadException([
    super.message = 'Failed to load model',
    super.stackTrace,
  ]);
}

/// Exception thrown when model download fails.
class ModelDownloadException extends ModelException {
  const ModelDownloadException([
    super.message = 'Failed to download model',
    super.stackTrace,
  ]);
}

/// Exception thrown when inference fails.
class InferenceException extends AppException {
  const InferenceException([
    super.message = 'Inference error occurred',
    super.stackTrace,
  ]);
}

/// Exception thrown when device resources are insufficient.
class InsufficientResourcesException extends AppException {
  const InsufficientResourcesException([
    super.message = 'Insufficient device resources',
    super.stackTrace,
  ]);
}

/// Exception thrown when thermal limits are exceeded.
class ThermalException extends AppException {
  const ThermalException([
    super.message = 'Device thermal limit exceeded',
    super.stackTrace,
  ]);
}

/// Exception thrown when screen capture fails.
class ScreenCaptureException extends AppException {
  const ScreenCaptureException([
    super.message = 'Screen capture failed',
    super.stackTrace,
  ]);
}

/// Exception thrown when permission is denied.
class PermissionDeniedException extends AppException {
  const PermissionDeniedException([
    super.message = 'Permission denied',
    super.stackTrace,
  ]);
}

/// Exception thrown when cache operations fail.
class CacheException extends AppException {
  const CacheException([
    super.message = 'Cache error occurred',
    super.stackTrace,
  ]);
}
