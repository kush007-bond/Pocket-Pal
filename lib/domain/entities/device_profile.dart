import 'package:equatable/equatable.dart';

import 'package:pocket_pal/domain/enums/device_tier.dart';

/// Device profile entity representing device capabilities.
class DeviceProfile extends Equatable {
  DeviceProfile({
    required this.deviceModel,
    required this.platform,
    required this.totalRamMb,
    required this.availableRamMb,
    required this.totalStorageMb,
    required this.availableStorageMb,
    required this.cpuArchitecture,
    required this.cpuCores,
    this.hasGpu = false,
    this.gpuModel,
    this.hasNpu = false,
    DeviceTier? tier,
    int? maxRecommendedParams,
  }) : tier = tier ?? DeviceTierExtension.fromRamMb(totalRamMb),
       maxRecommendedParams =
           maxRecommendedParams ??
           (tier ?? DeviceTierExtension.fromRamMb(totalRamMb))
               .maxParametersBillions;

  /// Device model name (e.g., "Pixel 8 Pro").
  final String deviceModel;

  /// Platform identifier (android, ios).
  final String platform;

  /// Total RAM in megabytes.
  final int totalRamMb;

  /// Available RAM in megabytes.
  final int availableRamMb;

  /// Total storage in megabytes.
  final int totalStorageMb;

  /// Available storage in megabytes.
  final int availableStorageMb;

  /// CPU architecture (e.g., "arm64-v8a").
  final String cpuArchitecture;

  /// Number of CPU cores.
  final int cpuCores;

  /// Whether the device has a GPU.
  final bool hasGpu;

  /// GPU model name if available.
  final String? gpuModel;

  /// Whether the device has an NPU (Neural Processing Unit).
  final bool hasNpu;

  /// Device tier classification.
  final DeviceTier tier;

  /// Maximum recommended model parameters in billions.
  final int maxRecommendedParams;

  /// Total RAM formatted as human-readable string.
  String get totalRamFormatted =>
      '${(totalRamMb / 1024).toStringAsFixed(1)} GB';

  /// Available RAM formatted as human-readable string.
  String get availableRamFormatted =>
      '${(availableRamMb / 1024).toStringAsFixed(1)} GB';

  /// Total storage formatted as human-readable string.
  String get totalStorageFormatted {
    if (totalStorageMb < 1024) return '$totalStorageMb MB';
    return '${(totalStorageMb / 1024).toStringAsFixed(0)} GB';
  }

  /// Available storage formatted as human-readable string.
  String get availableStorageFormatted {
    if (availableStorageMb < 1024) return '$availableStorageMb MB';
    return '${(availableStorageMb / 1024).toStringAsFixed(1)} GB';
  }

  /// Whether the device is Android.
  bool get isAndroid => platform.toLowerCase() == 'android';

  /// Whether the device is iOS.
  bool get isIOS => platform.toLowerCase() == 'ios';

  /// Check if a model can safely run on this device.
  bool canRunModel({
    required int requiredRamMb,
    required double parameterCount,
  }) {
    // Check available RAM with safety margin
    const safetyMarginMb = 500;
    if (availableRamMb < requiredRamMb + safetyMarginMb) {
      return false;
    }
    // Check parameter count against device tier
    return parameterCount <= maxRecommendedParams;
  }

  /// Create a copy with updated fields.
  DeviceProfile copyWith({
    String? deviceModel,
    String? platform,
    int? totalRamMb,
    int? availableRamMb,
    int? totalStorageMb,
    int? availableStorageMb,
    String? cpuArchitecture,
    int? cpuCores,
    bool? hasGpu,
    String? gpuModel,
    bool? hasNpu,
    DeviceTier? tier,
    int? maxRecommendedParams,
  }) {
    return DeviceProfile(
      deviceModel: deviceModel ?? this.deviceModel,
      platform: platform ?? this.platform,
      totalRamMb: totalRamMb ?? this.totalRamMb,
      availableRamMb: availableRamMb ?? this.availableRamMb,
      totalStorageMb: totalStorageMb ?? this.totalStorageMb,
      availableStorageMb: availableStorageMb ?? this.availableStorageMb,
      cpuArchitecture: cpuArchitecture ?? this.cpuArchitecture,
      cpuCores: cpuCores ?? this.cpuCores,
      hasGpu: hasGpu ?? this.hasGpu,
      gpuModel: gpuModel ?? this.gpuModel,
      hasNpu: hasNpu ?? this.hasNpu,
      tier: tier ?? this.tier,
      maxRecommendedParams: maxRecommendedParams ?? this.maxRecommendedParams,
    );
  }

  @override
  List<Object?> get props => [
    deviceModel,
    platform,
    totalRamMb,
    availableRamMb,
    totalStorageMb,
    availableStorageMb,
    cpuArchitecture,
    cpuCores,
    hasGpu,
    gpuModel,
    hasNpu,
    tier,
    maxRecommendedParams,
  ];
}
