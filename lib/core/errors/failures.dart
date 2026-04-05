import 'package:equatable/equatable.dart';

/// Base failure class for Result pattern error handling.
abstract class Failure extends Equatable {
  const Failure([
    this.message = 'An error occurred',
    this.properties = const [],
  ]);

  final String message;
  final List<Object?> properties;

  @override
  List<Object?> get props => [message, ...properties];
}

/// Failure due to network issues.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network connection failed']);
}

/// Failure due to server errors.
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error occurred']);
}

/// Failure due to local storage issues.
class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Storage operation failed']);
}

/// Failure due to cache issues.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache operation failed']);
}

/// Failure due to model operations.
class ModelFailure extends Failure {
  const ModelFailure([super.message = 'Model operation failed']);
}

/// Failure when model is incompatible with device.
class IncompatibleModelFailure extends ModelFailure {
  const IncompatibleModelFailure([
    super.message = 'Model is incompatible with this device',
  ]);
}

/// Failure due to inference errors.
class InferenceFailure extends Failure {
  const InferenceFailure([super.message = 'Inference failed']);
}

/// Failure due to insufficient resources.
class InsufficientResourcesFailure extends Failure {
  const InsufficientResourcesFailure([
    super.message = 'Insufficient device resources',
  ]);
}

/// Failure due to thermal issues.
class ThermalFailure extends Failure {
  const ThermalFailure([super.message = 'Device thermal limit exceeded']);
}

/// Failure due to permission issues.
class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission denied']);
}

/// Failure due to validation errors.
class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Validation failed']);
}

/// Failure due to unknown/unexpected errors.
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred']);
}
