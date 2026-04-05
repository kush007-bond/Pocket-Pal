# Device Optimization Skill

<skill>
name: device-optimization
description: Performance monitoring, thermal management, battery optimization, and resource management for on-device AI
version: 1.0.0
author: Pocket Pal Team
tags: [performance, thermal, battery, memory, optimization, monitoring]
</skill>

## Overview

This skill ensures Pocket Pal runs efficiently without damaging user devices:
- Real-time performance monitoring
- Thermal throttling and protection
- Battery-aware inference
- Memory management and optimization
- Device capability profiling
- Adaptive quality settings

## Device Profiling

### Capability Detection

```dart
class DeviceCapabilityProfiler {
  final MethodChannel _channel = const MethodChannel('com.pocketpal/device');

  Future<DeviceProfile> profileDevice() async {
    final results = await Future.wait([
      _getMemoryInfo(),
      _getCpuInfo(),
      _getGpuInfo(),
      _getStorageInfo(),
      _getThermalCapability(),
    ]);

    final memoryInfo = results[0] as MemoryInfo;
    final cpuInfo = results[1] as CpuInfo;
    final gpuInfo = results[2] as GpuInfo?;
    final storageInfo = results[3] as StorageInfo;
    final thermalCapability = results[4] as ThermalCapability;

    return DeviceProfile(
      // Memory
      totalRamMb: memoryInfo.totalMb,
      availableRamMb: memoryInfo.availableMb,

      // CPU
      cpuArchitecture: cpuInfo.architecture,
      cpuCores: cpuInfo.coreCount,
      cpuFrequencyMhz: cpuInfo.maxFrequencyMhz,
      supportedAbis: cpuInfo.supportedAbis,

      // GPU
      hasGpu: gpuInfo != null,
      gpuModel: gpuInfo?.model,
      gpuMemoryMb: gpuInfo?.memoryMb,

      // NPU
      hasNpu: await _hasNeuralEngine(),

      // Storage
      totalStorageMb: storageInfo.totalMb,
      availableStorageMb: storageInfo.availableMb,

      // Derived
      tier: _calculateTier(memoryInfo, cpuInfo, gpuInfo),
      maxRecommendedParams: _calculateMaxParams(memoryInfo, cpuInfo),
      thermalCapability: thermalCapability,
    );
  }

  DeviceTier _calculateTier(
    MemoryInfo memory,
    CpuInfo cpu,
    GpuInfo? gpu,
  ) {
    // Score-based tier calculation
    int score = 0;

    // Memory score (0-40 points)
    if (memory.totalMb >= 12000) score += 40;
    else if (memory.totalMb >= 8000) score += 30;
    else if (memory.totalMb >= 6000) score += 20;
    else if (memory.totalMb >= 4000) score += 10;

    // CPU score (0-30 points)
    if (cpu.coreCount >= 8 && cpu.maxFrequencyMhz >= 2800) score += 30;
    else if (cpu.coreCount >= 6 && cpu.maxFrequencyMhz >= 2400) score += 20;
    else if (cpu.coreCount >= 4) score += 10;

    // GPU score (0-30 points)
    if (gpu != null) {
      if (gpu.memoryMb != null && gpu.memoryMb! >= 2048) score += 30;
      else if (gpu.memoryMb != null && gpu.memoryMb! >= 1024) score += 20;
      else score += 10;
    }

    // Map score to tier
    if (score >= 80) return DeviceTier.ultra;
    if (score >= 60) return DeviceTier.high;
    if (score >= 40) return DeviceTier.mid;
    return DeviceTier.entry;
  }

  int _calculateMaxParams(MemoryInfo memory, CpuInfo cpu) {
    // Conservative formula: ~1GB RAM per 1B parameters for quantized models
    // Leave 2GB for system and app overhead
    final availableForModel = memory.totalMb - 2000;
    final maxParams = (availableForModel / 1200).floor(); // 1.2GB per B params

    // Cap based on CPU capability
    final cpuCap = cpu.coreCount >= 8 ? 13 : (cpu.coreCount >= 6 ? 7 : 3);

    return min(maxParams, cpuCap);
  }
}
```

### Device Profile Entity

```dart
@freezed
class DeviceProfile with _$DeviceProfile {
  const factory DeviceProfile({
    // Memory
    required int totalRamMb,
    required int availableRamMb,

    // CPU
    required String cpuArchitecture,
    required int cpuCores,
    required int cpuFrequencyMhz,
    required List<String> supportedAbis,

    // GPU
    required bool hasGpu,
    String? gpuModel,
    int? gpuMemoryMb,

    // NPU
    required bool hasNpu,

    // Storage
    required int totalStorageMb,
    required int availableStorageMb,

    // Derived
    required DeviceTier tier,
    required int maxRecommendedParams,
    required ThermalCapability thermalCapability,
  }) = _DeviceProfile;

  const DeviceProfile._();

  String get tierDisplayName => switch (tier) {
    DeviceTier.entry => 'Entry Level',
    DeviceTier.mid => 'Mid Range',
    DeviceTier.high => 'High End',
    DeviceTier.ultra => 'Ultra',
  };

  String get recommendation => switch (tier) {
    DeviceTier.entry => 'Recommended: Models up to 1B parameters',
    DeviceTier.mid => 'Recommended: Models up to 3B parameters',
    DeviceTier.high => 'Recommended: Models up to 7B parameters',
    DeviceTier.ultra => 'Recommended: Models up to 13B parameters',
  };
}
```

## Thermal Management

### Thermal States

```dart
enum ThermalState {
  /// Normal operating temperature
  nominal,

  /// Slightly elevated, still safe
  fair,

  /// High temperature, should reduce load
  serious,

  /// Critical temperature, must stop immediately
  critical,

  /// Emergency shutdown imminent
  emergency,
}

extension ThermalStateX on ThermalState {
  bool get shouldThrottle => index >= ThermalState.serious.index;
  bool get shouldPause => index >= ThermalState.critical.index;
  bool get isNormal => index <= ThermalState.fair.index;

  Color get indicatorColor => switch (this) {
    ThermalState.nominal => AppColors.success,
    ThermalState.fair => AppColors.success,
    ThermalState.serious => AppColors.warning,
    ThermalState.critical => AppColors.error,
    ThermalState.emergency => AppColors.error,
  };
}
```

### Thermal Monitor Service

```dart
class ThermalMonitorService {
  static const _channel = MethodChannel('com.pocketpal/thermal');

  final _thermalStateController = BehaviorSubject<ThermalState>.seeded(
    ThermalState.nominal,
  );

  Timer? _pollTimer;
  bool _isMonitoring = false;

  Stream<ThermalState> get thermalStateStream => _thermalStateController.stream;
  ThermalState get currentState => _thermalStateController.value;

  void startMonitoring({Duration interval = const Duration(seconds: 3)}) {
    if (_isMonitoring) return;
    _isMonitoring = true;

    _pollTimer = Timer.periodic(interval, (_) => _checkThermalState());
    _checkThermalState(); // Immediate first check
  }

  void stopMonitoring() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _isMonitoring = false;
  }

  Future<void> _checkThermalState() async {
    try {
      final stateIndex = await _channel.invokeMethod<int>('getThermalState');
      final state = ThermalState.values[stateIndex ?? 0];

      if (state != _thermalStateController.value) {
        _thermalStateController.add(state);
        _handleStateChange(state);
      }
    } catch (e) {
      // If we can't get thermal state, assume fair
      _thermalStateController.add(ThermalState.fair);
    }
  }

  void _handleStateChange(ThermalState newState) {
    switch (newState) {
      case ThermalState.nominal:
      case ThermalState.fair:
        // All good, nothing to do
        break;

      case ThermalState.serious:
        _emitThrottleWarning();
        break;

      case ThermalState.critical:
        _emitPauseCommand();
        _showThermalWarningNotification();
        break;

      case ThermalState.emergency:
        _emitEmergencyStop();
        _showCriticalThermalDialog();
        break;
    }
  }

  void _emitThrottleWarning() {
    ServiceLocator.eventBus.fire(ThermalThrottleEvent(
      message: 'Device is warm. Reducing inference speed.',
      reduceTo: 0.7, // Reduce to 70% speed
    ));
  }

  void _emitPauseCommand() {
    ServiceLocator.eventBus.fire(ThermalPauseEvent(
      message: 'Device overheating. Pausing AI to cool down.',
    ));
  }

  void _emitEmergencyStop() {
    ServiceLocator.eventBus.fire(ThermalEmergencyEvent(
      message: 'Critical temperature! Stopping all inference immediately.',
    ));
  }
}
```

### Android Thermal Implementation

```kotlin
// android/app/src/main/kotlin/.../ThermalPlugin.kt
class ThermalPlugin : FlutterPlugin, MethodCallHandler {
    private var thermalManager: ThermalManager? = null

    override fun onAttachedToEngine(binding: FlutterPluginBinding) {
        thermalManager = binding.applicationContext
            .getSystemService(Context.THERMAL_SERVICE) as ThermalManager
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getThermalState" -> {
                val status = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    thermalManager?.currentThermalStatus ?: 0
                } else {
                    // Fallback: estimate from CPU temperature
                    estimateThermalFromCpu()
                }
                result.success(mapAndroidThermalToApp(status))
            }
            "registerThermalCallback" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    thermalManager?.registerThermalStatusListener(
                        { status -> sendThermalUpdate(status) }
                    )
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun mapAndroidThermalToApp(androidStatus: Int): Int {
        // Android: THERMAL_STATUS_NONE(0) to THERMAL_STATUS_SHUTDOWN(6)
        // App: nominal(0) to emergency(4)
        return when (androidStatus) {
            0, 1 -> 0  // nominal
            2 -> 1     // fair
            3 -> 2     // serious
            4, 5 -> 3  // critical
            6 -> 4     // emergency
            else -> 0
        }
    }

    private fun estimateThermalFromCpu(): Int {
        // Read CPU temperature from sysfs
        try {
            val temp = File("/sys/class/thermal/thermal_zone0/temp")
                .readText().trim().toInt() / 1000 // Convert from milli-celsius

            return when {
                temp < 45 -> 0  // nominal
                temp < 55 -> 1  // fair
                temp < 70 -> 2  // serious
                temp < 85 -> 3  // critical
                else -> 4       // emergency
            }
        } catch (e: Exception) {
            return 0 // Assume nominal if can't read
        }
    }
}
```

## Memory Management

### Memory Monitor

```dart
class MemoryMonitorService {
  static const _channel = MethodChannel('com.pocketpal/memory');

  final _memoryStateController = BehaviorSubject<MemoryState>();

  Stream<MemoryState> get memoryStateStream => _memoryStateController.stream;

  Future<MemoryState> getCurrentMemoryState() async {
    final result = await _channel.invokeMapMethod<String, int>('getMemoryInfo');

    return MemoryState(
      totalMb: result!['total']!,
      availableMb: result['available']!,
      usedByAppMb: result['usedByApp']!,
      usedByModelMb: result['usedByModel'] ?? 0,
    );
  }

  Future<bool> hasEnoughMemoryFor(int requiredMb) async {
    final state = await getCurrentMemoryState();
    const safetyMargin = 500; // Keep 500MB free for system

    return state.availableMb >= requiredMb + safetyMargin;
  }

  Future<void> optimizeMemory() async {
    // Request native memory optimization
    await _channel.invokeMethod('optimizeMemory');

    // Trigger Dart garbage collection hint
    // Note: This is just a hint, not guaranteed
    await Future.delayed(Duration.zero);
  }
}

@freezed
class MemoryState with _$MemoryState {
  const factory MemoryState({
    required int totalMb,
    required int availableMb,
    required int usedByAppMb,
    required int usedByModelMb,
  }) = _MemoryState;

  const MemoryState._();

  double get usagePercent => (totalMb - availableMb) / totalMb * 100;

  bool get isLow => availableMb < 500;
  bool get isCritical => availableMb < 200;

  String get statusText {
    if (isCritical) return 'Critical';
    if (isLow) return 'Low';
    return 'Normal';
  }
}
```

### Low Memory Handler

```dart
class LowMemoryHandler {
  final MemoryMonitorService _memoryMonitor;
  final InferenceEngine _inferenceEngine;

  void setupLowMemoryListener() {
    _memoryMonitor.memoryStateStream
        .where((state) => state.isCritical)
        .listen((_) => _handleLowMemory());
  }

  Future<void> _handleLowMemory() async {
    ServiceLocator.logger.w('Low memory detected, taking action');

    // Step 1: Pause current inference
    await _inferenceEngine.pause();

    // Step 2: Clear any cached data
    await _clearCaches();

    // Step 3: Request memory optimization
    await _memoryMonitor.optimizeMemory();

    // Step 4: Check if memory recovered
    final state = await _memoryMonitor.getCurrentMemoryState();

    if (state.isCritical) {
      // Memory still critical - unload model
      await _inferenceEngine.unloadModel();
      _showMemoryWarningDialog();
    } else {
      // Memory recovered - resume inference
      await _inferenceEngine.resume();
    }
  }

  Future<void> _clearCaches() async {
    // Clear image caches
    imageCache.clear();
    imageCache.clearLiveImages();

    // Clear any other app caches
    await ref.read(cacheManagerProvider).emptyCache();
  }
}
```

## Battery Optimization

### Battery-Aware Inference

```dart
class BatteryAwareInferenceManager {
  final BatteryPlus _battery = BatteryPlus();

  late StreamSubscription _batterySubscription;
  BatteryState _currentBatteryState = BatteryState.full;
  int _currentBatteryLevel = 100;

  void init() {
    _batterySubscription = _battery.onBatteryStateChanged.listen((state) {
      _currentBatteryState = state;
    });

    _updateBatteryLevel();
  }

  Future<void> _updateBatteryLevel() async {
    _currentBatteryLevel = await _battery.batteryLevel;
  }

  InferenceConfig getOptimalConfig() {
    // Charging - full performance
    if (_currentBatteryState == BatteryState.charging) {
      return InferenceConfig.highPerformance();
    }

    // Battery level based optimization
    if (_currentBatteryLevel > 50) {
      return InferenceConfig.balanced();
    } else if (_currentBatteryLevel > 20) {
      return InferenceConfig.batterySaver();
    } else {
      return InferenceConfig.ultraSaver();
    }
  }

  bool shouldWarnAboutBattery() {
    return _currentBatteryState != BatteryState.charging &&
        _currentBatteryLevel < 30;
  }

  void dispose() {
    _batterySubscription.cancel();
  }
}

@freezed
class InferenceConfig with _$InferenceConfig {
  const factory InferenceConfig({
    required int threads,
    required int batchSize,
    required bool useGpu,
    required Duration throttleDelay,
  }) = _InferenceConfig;

  factory InferenceConfig.highPerformance() => const InferenceConfig(
    threads: 6,
    batchSize: 512,
    useGpu: true,
    throttleDelay: Duration.zero,
  );

  factory InferenceConfig.balanced() => const InferenceConfig(
    threads: 4,
    batchSize: 256,
    useGpu: true,
    throttleDelay: Duration(milliseconds: 10),
  );

  factory InferenceConfig.batterySaver() => const InferenceConfig(
    threads: 2,
    batchSize: 128,
    useGpu: false,
    throttleDelay: Duration(milliseconds: 50),
  );

  factory InferenceConfig.ultraSaver() => const InferenceConfig(
    threads: 1,
    batchSize: 64,
    useGpu: false,
    throttleDelay: Duration(milliseconds: 100),
  );
}
```

## Performance Metrics

### Metrics Collection

```dart
class PerformanceMetricsService {
  final _metricsController = StreamController<PerformanceMetrics>.broadcast();

  Stream<PerformanceMetrics> get metricsStream => _metricsController.stream;

  Stopwatch? _inferenceStopwatch;
  int _tokenCount = 0;
  final List<double> _recentTokensPerSecond = [];

  void startInferenceTracking() {
    _inferenceStopwatch = Stopwatch()..start();
    _tokenCount = 0;
  }

  void recordToken() {
    _tokenCount++;

    if (_inferenceStopwatch != null &&
        _inferenceStopwatch!.elapsedMilliseconds > 0) {
      final tps = _tokenCount /
          (_inferenceStopwatch!.elapsedMilliseconds / 1000);

      _recentTokensPerSecond.add(tps);
      if (_recentTokensPerSecond.length > 100) {
        _recentTokensPerSecond.removeAt(0);
      }
    }
  }

  void emitMetrics(MemoryState memory, ThermalState thermal) {
    final avgTps = _recentTokensPerSecond.isNotEmpty
        ? _recentTokensPerSecond.reduce((a, b) => a + b) /
            _recentTokensPerSecond.length
        : 0.0;

    _metricsController.add(PerformanceMetrics(
      tokensPerSecond: avgTps,
      totalTokensGenerated: _tokenCount,
      memoryUsedMb: memory.usedByModelMb,
      memoryAvailableMb: memory.availableMb,
      thermalState: thermal,
      timestamp: DateTime.now(),
    ));
  }

  void stopInferenceTracking() {
    _inferenceStopwatch?.stop();
    _inferenceStopwatch = null;
  }
}

@freezed
class PerformanceMetrics with _$PerformanceMetrics {
  const factory PerformanceMetrics({
    required double tokensPerSecond,
    required int totalTokensGenerated,
    required int memoryUsedMb,
    required int memoryAvailableMb,
    required ThermalState thermalState,
    required DateTime timestamp,
  }) = _PerformanceMetrics;
}
```

### Performance Display Widget

```dart
class PerformanceIndicator extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(performanceMetricsProvider);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tokens per second
          _MetricChip(
            icon: Icons.speed,
            value: '${metrics.tokensPerSecond.toStringAsFixed(1)} t/s',
            tooltip: 'Tokens per second',
          ),

          const SizedBox(width: Spacing.sm),

          // Memory usage
          _MetricChip(
            icon: Icons.memory,
            value: '${metrics.memoryUsedMb} MB',
            tooltip: 'Model memory usage',
          ),

          const SizedBox(width: Spacing.sm),

          // Thermal indicator
          _ThermalIndicator(state: metrics.thermalState),
        ],
      ),
    );
  }
}

class _ThermalIndicator extends StatelessWidget {
  final ThermalState state;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Device temperature: ${state.name}',
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: state.indicatorColor,
        ),
      ),
    );
  }
}
```

## Settings UI

```dart
class PerformanceSettingsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Performance',
      children: [
        SwitchSettingsTile(
          title: 'Battery Saver Mode',
          subtitle: 'Reduce performance to save battery',
          icon: Icons.battery_saver,
          provider: batterySaverProvider,
        ),

        SwitchSettingsTile(
          title: 'Thermal Protection',
          subtitle: 'Automatically pause when device is hot',
          icon: Icons.thermostat,
          provider: thermalProtectionProvider,
        ),

        SliderSettingsTile(
          title: 'Max CPU Threads',
          subtitle: 'More threads = faster but hotter',
          icon: Icons.developer_board,
          min: 1,
          max: 8,
          provider: maxThreadsProvider,
        ),

        ListSettingsTile(
          title: 'GPU Acceleration',
          subtitle: 'Use GPU for faster inference',
          icon: Icons.auto_graph,
          options: ['Off', 'Auto', 'Always'],
          provider: gpuAccelerationProvider,
        ),
      ],
    );
  }
}
```
