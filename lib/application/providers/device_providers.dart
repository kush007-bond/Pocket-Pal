import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/domain/entities/device_profile.dart';
import 'package:pocket_pal/domain/repositories/device_repository.dart';
import 'package:pocket_pal/infrastructure/repositories/device_repository_impl.dart';

/// Provider for the device repository.
final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return DeviceRepositoryImpl();
});

/// Provider for the device profile.
final deviceProfileProvider = FutureProvider<DeviceProfile>((ref) async {
  final repository = ref.watch(deviceRepositoryProvider);
  return repository.getDeviceProfile();
});

/// Provider for available RAM.
final availableRamProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(deviceRepositoryProvider);
  return repository.getAvailableRamMb();
});

/// Provider for battery level.
final batteryLevelProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(deviceRepositoryProvider);
  return repository.getBatteryLevel();
});

/// Provider for thermal state.
final thermalStateProvider = StreamProvider<ThermalState>((ref) {
  final repository = ref.watch(deviceRepositoryProvider);
  return repository.thermalStateStream;
});

/// Provider to check if device meets minimum requirements.
final meetsRequirementsProvider = FutureProvider<bool>((ref) async {
  final repository = ref.watch(deviceRepositoryProvider);
  return repository.meetsMinimumRequirements();
});
