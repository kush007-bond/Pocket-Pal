/// Device tier enumeration.
///
/// Classifies devices by their capabilities for model inference.
enum DeviceTier {
  /// Entry-level devices (4GB RAM)
  entry,

  /// Mid-range devices (6-8GB RAM)
  mid,

  /// High-end devices (8-12GB RAM)
  high,

  /// Ultra/flagship devices (12GB+ RAM)
  ultra,
}

/// Extension methods for [DeviceTier].
extension DeviceTierExtension on DeviceTier {
  /// Display name for the tier.
  String get displayName {
    switch (this) {
      case DeviceTier.entry:
        return 'Entry';
      case DeviceTier.mid:
        return 'Mid-Range';
      case DeviceTier.high:
        return 'High-End';
      case DeviceTier.ultra:
        return 'Ultra';
    }
  }

  /// Maximum recommended model parameters (in billions).
  int get maxParametersBillions {
    switch (this) {
      case DeviceTier.entry:
        return 1;
      case DeviceTier.mid:
        return 3;
      case DeviceTier.high:
        return 7;
      case DeviceTier.ultra:
        return 13;
    }
  }

  /// RAM range description.
  String get ramDescription {
    switch (this) {
      case DeviceTier.entry:
        return '≤4 GB';
      case DeviceTier.mid:
        return '6-8 GB';
      case DeviceTier.high:
        return '8-12 GB';
      case DeviceTier.ultra:
        return '12+ GB';
    }
  }

  /// Determine tier from RAM amount.
  static DeviceTier fromRamMb(int ramMb) {
    if (ramMb >= 12288) return DeviceTier.ultra;
    if (ramMb >= 8192) return DeviceTier.high;
    if (ramMb >= 6144) return DeviceTier.mid;
    return DeviceTier.entry;
  }
}
