import 'package:pocket_pal/domain/entities/device_profile.dart';

/// Thermal state of the device.
enum ThermalState {
  /// Normal operating temperature
  nominal,

  /// Slightly elevated temperature
  fair,

  /// High temperature, performance may be reduced
  serious,

  /// Critical temperature, immediate action needed
  critical,
}

/// Repository interface for device information.
abstract class DeviceRepository {
  /// Get the device profile.
  Future<DeviceProfile> getDeviceProfile();

  /// Get current available RAM.
  Future<int> getAvailableRamMb();

  /// Get current available storage.
  Future<int> getAvailableStorageMb();

  /// Get current battery level (0-100).
  Future<int> getBatteryLevel();

  /// Check if device is charging.
  Future<bool> isCharging();

  /// Get current thermal state.
  Future<ThermalState> getThermalState();

  /// Stream of thermal state changes.
  Stream<ThermalState> get thermalStateStream;

  /// Stream of memory usage updates.
  Stream<int> get memoryUsageStream;

  /// Get CPU usage percentage.
  Future<double> getCpuUsage();

  /// Check if device meets minimum requirements for the app.
  Future<bool> meetsMinimumRequirements();
}
