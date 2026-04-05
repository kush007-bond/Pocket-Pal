import 'package:pocket_pal/domain/entities/ai_model.dart';
import 'package:pocket_pal/domain/repositories/device_repository.dart';

/// Result of a model compatibility check.
enum CompatibilityLevel {
  /// Model is fully compatible
  compatible,

  /// Model may cause performance issues
  warning,

  /// Model is too large for this device
  incompatible,
}

/// Detailed compatibility result.
class CompatibilityResult {
  const CompatibilityResult({
    required this.level,
    required this.message,
    this.warnings = const [],
  });

  final CompatibilityLevel level;
  final String message;
  final List<String> warnings;

  bool get isCompatible => level == CompatibilityLevel.compatible;
  bool get hasWarnings => level == CompatibilityLevel.warning;
  bool get isIncompatible => level == CompatibilityLevel.incompatible;
}

/// Use case for checking model compatibility with device.
class CheckModelCompatibilityUseCase {
  const CheckModelCompatibilityUseCase(this._repository);

  final DeviceRepository _repository;

  /// Execute the use case.
  Future<CompatibilityResult> call(AIModel model) async {
    final profile = await _repository.getDeviceProfile();
    final warnings = <String>[];

    // Check RAM requirements
    final availableRam = await _repository.getAvailableRamMb();
    const safetyMargin = 500; // MB

    if (model.requiredRamMb > profile.totalRamMb) {
      return CompatibilityResult(
        level: CompatibilityLevel.incompatible,
        message:
            'Model requires ${model.requiredRamMb}MB RAM but device only has ${profile.totalRamMb}MB',
      );
    }

    if (model.requiredRamMb + safetyMargin > availableRam) {
      warnings.add('Low available RAM - may need to close other apps');
    }

    // Check parameter count
    if (model.parameterCount > profile.maxRecommendedParams) {
      warnings.add('Model is larger than recommended for this device tier');
    }

    // Check storage
    final availableStorage = await _repository.getAvailableStorageMb();
    final requiredStorageMb = (model.fileSizeBytes / (1024 * 1024)).ceil();

    if (requiredStorageMb > availableStorage) {
      return CompatibilityResult(
        level: CompatibilityLevel.incompatible,
        message:
            'Insufficient storage: need ${requiredStorageMb}MB but only ${availableStorage}MB available',
      );
    }

    if (warnings.isEmpty) {
      return const CompatibilityResult(
        level: CompatibilityLevel.compatible,
        message: 'Model is compatible with your device',
      );
    }

    return CompatibilityResult(
      level: CompatibilityLevel.warning,
      message: 'Model may run with reduced performance',
      warnings: warnings,
    );
  }
}
