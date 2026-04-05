import 'package:pocket_pal/domain/entities/device_profile.dart';
import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/repositories/device_repository.dart';
import 'package:pocket_pal/domain/use_cases/device/check_model_compatibility.dart';

/// Use case for checking HuggingFace model file compatibility.
class CheckHFModelCompatibilityUseCase {
  const CheckHFModelCompatibilityUseCase(this._deviceRepository);

  final DeviceRepository _deviceRepository;

  /// Check compatibility of a GGUF file with the current device.
  Future<CompatibilityResult> call(HuggingFaceModelFile file) async {
    final profile = await _deviceRepository.getDeviceProfile();
    final availableStorage = await _deviceRepository.getAvailableStorageMb();
    final availableRam = await _deviceRepository.getAvailableRamMb();

    final warnings = <String>[];

    // Check storage
    final requiredStorageMb = (file.sizeBytes / (1024 * 1024)).ceil();
    if (requiredStorageMb > availableStorage) {
      return CompatibilityResult(
        level: CompatibilityLevel.incompatible,
        message:
            'Insufficient storage: need ${_formatSize(requiredStorageMb)} but only ${_formatSize(availableStorage)} available',
      );
    }

    if (requiredStorageMb > availableStorage * 0.8) {
      warnings.add('Storage will be tight after download');
    }

    // Check RAM
    final requiredRamMb = file.estimatedRamMb;
    if (requiredRamMb > profile.totalRamMb) {
      return CompatibilityResult(
        level: CompatibilityLevel.incompatible,
        message:
            'Model requires ~${_formatSize(requiredRamMb)} RAM but device only has ${_formatSize(profile.totalRamMb)}',
      );
    }

    if (requiredRamMb > availableRam) {
      warnings.add(
        'May need to close other apps (needs ~${_formatSize(requiredRamMb)} RAM)',
      );
    }

    // Check against device tier recommendations
    if (requiredRamMb > profile.maxRecommendedParams) {
      warnings.add('Model is larger than recommended for this device tier');
    }

    if (warnings.isEmpty) {
      return CompatibilityResult(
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

  /// Check compatibility with a specific device profile.
  Future<CompatibilityResult> callWithProfile({
    required HuggingFaceModelFile file,
    required DeviceProfile profile,
    required int availableStorageMb,
    required int availableRamMb,
  }) async {
    final warnings = <String>[];

    // Check storage
    final requiredStorageMb = (file.sizeBytes / (1024 * 1024)).ceil();
    if (requiredStorageMb > availableStorageMb) {
      return CompatibilityResult(
        level: CompatibilityLevel.incompatible,
        message:
            'Insufficient storage: need ${_formatSize(requiredStorageMb)} but only ${_formatSize(availableStorageMb)} available',
      );
    }

    // Check RAM
    final requiredRamMb = file.estimatedRamMb;
    if (requiredRamMb > profile.totalRamMb) {
      return CompatibilityResult(
        level: CompatibilityLevel.incompatible,
        message:
            'Model requires ~${_formatSize(requiredRamMb)} RAM but device only has ${_formatSize(profile.totalRamMb)}',
      );
    }

    if (requiredRamMb > availableRamMb) {
      warnings.add('May need to close other apps');
    }

    if (warnings.isEmpty) {
      return CompatibilityResult(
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

  String _formatSize(int mb) {
    if (mb >= 1024) {
      return '${(mb / 1024).toStringAsFixed(1)} GB';
    }
    return '$mb MB';
  }
}
