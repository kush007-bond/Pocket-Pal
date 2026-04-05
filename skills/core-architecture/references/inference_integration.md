# Inference Engine Integration Guide

## Supported Inference Backends

| Backend | Model Format | Platform | Use Case |
|---------|--------------|----------|----------|
| llama.cpp | GGUF | Android, iOS | LLM inference |
| ONNX Runtime | ONNX | Android, iOS | Vision, general ML |
| TensorFlow Lite | TFLite | Android, iOS | Lightweight models |
| Core ML | mlmodel | iOS only | Apple-optimized |

## llama.cpp Integration

### Building Native Libraries

#### Android (arm64-v8a)
```bash
# Clone llama.cpp
git clone https://github.com/ggerganov/llama.cpp
cd llama.cpp

# Build for Android
mkdir build-android && cd build-android
cmake .. \
  -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-24 \
  -DBUILD_SHARED_LIBS=ON \
  -DLLAMA_NATIVE=OFF

make -j$(nproc)

# Copy libllama.so to android/app/src/main/jniLibs/arm64-v8a/
```

#### iOS
```bash
# Build for iOS
mkdir build-ios && cd build-ios
cmake .. \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
  -DBUILD_SHARED_LIBS=ON

make -j$(nproc)

# Create framework or copy to ios/Frameworks/
```

### FFI Bindings

```dart
// infrastructure/inference/llama_cpp/llama_bindings.dart
import 'dart:ffi';
import 'dart:io';

typedef LlamaModelLoadNative = Pointer<Void> Function(
  Pointer<Utf8> modelPath,
  Int32 nCtx,
  Int32 nGpuLayers,
);
typedef LlamaModelLoad = Pointer<Void> Function(
  Pointer<Utf8> modelPath,
  int nCtx,
  int nGpuLayers,
);

typedef LlamaGenerateNative = Pointer<Utf8> Function(
  Pointer<Void> model,
  Pointer<Utf8> prompt,
  Int32 maxTokens,
  Float temperature,
);
typedef LlamaGenerate = Pointer<Utf8> Function(
  Pointer<Void> model,
  Pointer<Utf8> prompt,
  int maxTokens,
  double temperature,
);

class LlamaBindings {
  late final DynamicLibrary _lib;

  late final LlamaModelLoad loadModel;
  late final LlamaGenerate generate;
  // ... other bindings

  LlamaBindings() {
    _lib = _loadLibrary();
    _bindFunctions();
  }

  DynamicLibrary _loadLibrary() {
    if (Platform.isAndroid) {
      return DynamicLibrary.open('libllama.so');
    } else if (Platform.isIOS) {
      return DynamicLibrary.process(); // Statically linked
    }
    throw UnsupportedError('Platform not supported');
  }

  void _bindFunctions() {
    loadModel = _lib
        .lookup<NativeFunction<LlamaModelLoadNative>>('llama_load_model')
        .asFunction();
    generate = _lib
        .lookup<NativeFunction<LlamaGenerateNative>>('llama_generate')
        .asFunction();
  }
}
```

### Engine Implementation

```dart
// infrastructure/inference/llama_cpp/llama_engine.dart
class LlamaCppEngine implements InferenceEngine {
  final LlamaBindings _bindings;
  Pointer<Void>? _model;
  ModelInfo? _modelInfo;

  final _metricsController = StreamController<InferenceMetrics>.broadcast();

  LlamaCppEngine() : _bindings = LlamaBindings();

  @override
  bool get isLoaded => _model != null;

  @override
  ModelInfo? get loadedModelInfo => _modelInfo;

  @override
  Stream<InferenceMetrics> get metricsStream => _metricsController.stream;

  @override
  Future<void> loadModel(String modelPath, ModelConfig config) async {
    if (_model != null) {
      await unloadModel();
    }

    final pathPtr = modelPath.toNativeUtf8();

    try {
      _model = _bindings.loadModel(
        pathPtr,
        config.contextLength,
        config.gpuLayers,
      );

      if (_model == nullptr) {
        throw ModelLoadException('Failed to load model from $modelPath');
      }

      _modelInfo = ModelInfo(
        path: modelPath,
        contextLength: config.contextLength,
        loadedAt: DateTime.now(),
      );
    } finally {
      malloc.free(pathPtr);
    }
  }

  @override
  Future<void> unloadModel() async {
    if (_model != null) {
      _bindings.freeModel(_model!);
      _model = null;
      _modelInfo = null;
    }
  }

  @override
  Stream<String> generate(String prompt, GenerationParams params) async* {
    if (_model == null) {
      throw StateError('No model loaded');
    }

    final promptPtr = prompt.toNativeUtf8();
    final startTime = DateTime.now();
    int tokenCount = 0;

    try {
      // Streaming generation with isolate for non-blocking
      await for (final token in _generateInIsolate(promptPtr, params)) {
        tokenCount++;
        yield token;

        // Emit metrics periodically
        if (tokenCount % 10 == 0) {
          final elapsed = DateTime.now().difference(startTime);
          _metricsController.add(InferenceMetrics(
            tokensGenerated: tokenCount,
            tokensPerSecond: tokenCount / elapsed.inSeconds,
            memoryUsedMb: await _getMemoryUsage(),
          ));
        }
      }
    } finally {
      malloc.free(promptPtr);
    }
  }

  Stream<String> _generateInIsolate(
    Pointer<Utf8> prompt,
    GenerationParams params,
  ) {
    // Implement isolate-based generation for non-blocking UI
    // ...
  }
}
```

## ONNX Runtime Integration

### Setup

```yaml
# pubspec.yaml
dependencies:
  onnxruntime: ^1.16.0
```

### Vision Model Implementation

```dart
// infrastructure/inference/onnx/onnx_vision_engine.dart
class OnnxVisionEngine implements VisionEngine {
  OrtSession? _session;
  final OrtEnv _env = OrtEnv.instance;

  @override
  Future<void> loadModel(String modelPath) async {
    final sessionOptions = OrtSessionOptions()
      ..setInterOpNumThreads(2)
      ..setIntraOpNumThreads(4);

    _session = OrtSession.fromFile(File(modelPath), sessionOptions);
  }

  @override
  Future<String> analyzeImage(Uint8List imageBytes, String query) async {
    if (_session == null) {
      throw StateError('Vision model not loaded');
    }

    // Preprocess image
    final inputTensor = _preprocessImage(imageBytes);

    // Run inference
    final inputs = {'image': inputTensor};
    final outputs = _session!.run(inputs);

    // Process outputs
    final features = outputs['features']!.value as List<double>;

    // Combine with text query for multimodal response
    return _generateResponse(features, query);
  }

  OrtValueTensor _preprocessImage(Uint8List bytes) {
    // Decode image
    final image = img.decodeImage(bytes)!;

    // Resize to model input size (e.g., 224x224)
    final resized = img.copyResize(image, width: 224, height: 224);

    // Normalize and convert to float tensor
    final float32Data = Float32List(3 * 224 * 224);
    int idx = 0;
    for (int c = 0; c < 3; c++) {
      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resized.getPixel(x, y);
          final value = c == 0 ? pixel.r : (c == 1 ? pixel.g : pixel.b);
          float32Data[idx++] = (value / 255.0 - 0.485) / 0.229; // ImageNet norm
        }
      }
    }

    return OrtValueTensor.createTensorWithDataList(
      float32Data,
      [1, 3, 224, 224],
    );
  }
}
```

## Memory Management

### Pre-load Memory Check

```dart
class MemoryManager {
  static const int _safetyMarginMb = 500;

  final DeviceInfoService _deviceInfo;

  Future<MemoryCheckResult> checkModelFits(AIModel model) async {
    final available = await _deviceInfo.getAvailableMemory();
    final required = model.requiredRamMb + _safetyMarginMb;

    if (available >= required) {
      return MemoryCheckResult.ok;
    } else if (available >= model.requiredRamMb) {
      return MemoryCheckResult.tight;
    } else {
      return MemoryCheckResult.insufficient;
    }
  }

  Future<void> prepareForInference() async {
    // Suggest garbage collection
    // This is a hint, not guaranteed
    await Future.delayed(Duration.zero);
  }
}
```

### Thermal Monitoring

```dart
class ThermalMonitor {
  final _thermalController = StreamController<ThermalState>.broadcast();
  Timer? _pollTimer;

  Stream<ThermalState> get thermalStream => _thermalController.stream;

  void startMonitoring() {
    _pollTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _checkThermal(),
    );
  }

  Future<void> _checkThermal() async {
    final state = await _getPlatformThermalState();
    _thermalController.add(state);

    if (state == ThermalState.critical) {
      // Emit event to pause inference
    }
  }

  Future<ThermalState> _getPlatformThermalState() async {
    // Platform channel to native thermal APIs
    final result = await _channel.invokeMethod('getThermalState');
    return ThermalState.values[result as int];
  }

  void stopMonitoring() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }
}
```

## Platform Channels

### Android Implementation

```kotlin
// android/app/src/main/kotlin/.../InferencePlugin.kt
class InferencePlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getThermalState" -> {
                val thermalManager = context.getSystemService(Context.THERMAL_SERVICE)
                    as ThermalManager
                val status = thermalManager.currentThermalStatus
                result.success(status)
            }
            "getAvailableMemory" -> {
                val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE)
                    as ActivityManager
                val memInfo = ActivityManager.MemoryInfo()
                activityManager.getMemoryInfo(memInfo)
                result.success(memInfo.availMem / (1024 * 1024)) // MB
            }
            else -> result.notImplemented()
        }
    }
}
```

### iOS Implementation

```swift
// ios/Runner/InferencePlugin.swift
import Flutter
import UIKit

public class InferencePlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "com.pocketpal/inference",
            binaryMessenger: registrar.messenger()
        )
        let instance = InferencePlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getThermalState":
            let state = ProcessInfo.processInfo.thermalState.rawValue
            result(state)
        case "getAvailableMemory":
            var info = mach_task_basic_info()
            var count = mach_msg_type_number_t(
                MemoryLayout<mach_task_basic_info>.size
            ) / 4
            let result = withUnsafeMutablePointer(to: &info) {
                $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                    task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
                }
            }
            // Return available memory in MB
            result(Int64(ProcessInfo.processInfo.physicalMemory - info.resident_size) / (1024 * 1024))
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
```
