import 'dart:async';
import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:disk_space_plus/disk_space_plus.dart';
import 'package:system_info_plus/system_info_plus.dart';

import 'package:pocket_pal/domain/entities/device_profile.dart';
import 'package:pocket_pal/domain/repositories/device_repository.dart';

/// Implementation of DeviceRepository.
class DeviceRepositoryImpl implements DeviceRepository {
  DeviceRepositoryImpl({DeviceInfoPlugin? deviceInfo, Battery? battery})
    : _deviceInfo = deviceInfo ?? DeviceInfoPlugin(),
      _battery = battery ?? Battery();

  final DeviceInfoPlugin _deviceInfo;
  final Battery _battery;

  final _thermalController = StreamController<ThermalState>.broadcast();
  final _memoryController = StreamController<int>.broadcast();

  @override
  Future<DeviceProfile> getDeviceProfile() async {
    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      return DeviceProfile(
        deviceModel: androidInfo.model,
        platform: 'android',
        totalRamMb: await _getTotalRamMb(),
        availableRamMb: await getAvailableRamMb(),
        totalStorageMb: 0, // TODO: Get from storage info
        availableStorageMb: await getAvailableStorageMb(),
        cpuArchitecture: androidInfo.supportedAbis.first,
        cpuCores: _estimateCores(),
        hasGpu: true, // Most Android devices have GPU
        hasNpu: androidInfo.version.sdkInt >= 29, // Android 10+ may have NPU
      );
    } else if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      return DeviceProfile(
        deviceModel: iosInfo.model,
        platform: 'ios',
        totalRamMb: await _getTotalRamMb(),
        availableRamMb: await getAvailableRamMb(),
        totalStorageMb: 0, // TODO: Get from storage info
        availableStorageMb: await getAvailableStorageMb(),
        cpuArchitecture: 'arm64',
        cpuCores: _estimateCores(),
        hasGpu: true,
        hasNpu: true, // All recent iOS devices have Neural Engine
      );
    }

    throw UnsupportedError('Unsupported platform');
  }

  Future<int> _getTotalRamMb() async {
    try {
      final ram = await SystemInfoPlus.physicalMemory;
      return ram ?? 4096; // Fallback to 4GB if null
    } catch (e) {
      return 4096; // Default to 4GB on error
    }
  }

  int _estimateCores() {
    return Platform.numberOfProcessors;
  }

  @override
  Future<int> getAvailableRamMb() async {
    try {
      // SystemInfoPlus.physicalMemory returns total RAM in MB
      // For available RAM, we estimate ~60% of total as typical available
      final totalRam = await SystemInfoPlus.physicalMemory;
      if (totalRam != null) {
        // Return total RAM - apps typically have access to most of it
        return totalRam;
      }
      return 4096; // Fallback to 4GB
    } catch (e) {
      return 4096; // Default fallback
    }
  }

  @override
  Future<int> getAvailableStorageMb() async {
    try {
      final diskSpace = DiskSpacePlus();
      final freeSpace = await diskSpace.getFreeDiskSpace;
      if (freeSpace != null) {
        // getFreeDiskSpace returns in MB
        return freeSpace.toInt();
      }
      return 10240; // Fallback to 10GB
    } catch (e) {
      return 10240; // Default fallback
    }
  }

  @override
  Future<int> getBatteryLevel() async {
    return _battery.batteryLevel;
  }

  @override
  Future<bool> isCharging() async {
    final state = await _battery.batteryState;
    return state == BatteryState.charging || state == BatteryState.full;
  }

  @override
  Future<ThermalState> getThermalState() async {
    // TODO: Implement native thermal query
    return ThermalState.nominal;
  }

  @override
  Stream<ThermalState> get thermalStateStream => _thermalController.stream;

  @override
  Stream<int> get memoryUsageStream => _memoryController.stream;

  @override
  Future<double> getCpuUsage() async {
    // TODO: Implement native CPU usage query
    return 0.0;
  }

  @override
  Future<bool> meetsMinimumRequirements() async {
    final profile = await getDeviceProfile();

    // Check minimum requirements
    if (profile.totalRamMb < 4096) return false;
    if (profile.availableStorageMb < 2048) return false;

    return true;
  }

  /// Dispose resources.
  void dispose() {
    _thermalController.close();
    _memoryController.close();
  }
}
