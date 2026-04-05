import 'package:pocket_pal/domain/entities/device_profile.dart';
import 'package:pocket_pal/domain/repositories/device_repository.dart';

/// Use case for getting device profile.
class GetDeviceProfileUseCase {
  const GetDeviceProfileUseCase(this._repository);

  final DeviceRepository _repository;

  /// Execute the use case.
  Future<DeviceProfile> call() async {
    return _repository.getDeviceProfile();
  }
}
