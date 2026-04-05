# Core Architecture Skill

<skill>
name: core-architecture
description: Backend architecture, data layer, inference engine integration, and core services for Pocket Pal
version: 1.0.0
author: Pocket Pal Team
tags: [backend, architecture, flutter, dart, ffi, inference]
</skill>

## Overview

This skill handles the core backend architecture of Pocket Pal, including:
- Clean Architecture implementation (Domain, Data, Presentation layers)
- Inference engine integration (llama.cpp, ONNX, TFLite)
- Database and local storage management
- Service layer and dependency injection
- Platform channel communication with native code

## Project Structure

```
lib/
├── core/                       # Core utilities and services
│   ├── constants/              # App-wide constants
│   ├── errors/                 # Custom exceptions and failures
│   ├── extensions/             # Dart extensions
│   ├── services/               # Core services (DI, logging, etc.)
│   ├── providers/              # Global Riverpod providers
│   ├── router/                 # Navigation (go_router)
│   ├── theme/                  # App theming
│   └── utils/                  # Utility functions
│
├── domain/                     # Business logic layer
│   ├── entities/               # Core business objects
│   ├── repositories/           # Abstract repository contracts
│   └── usecases/               # Application business rules
│
├── data/                       # Data layer
│   ├── datasources/            # Local and remote data sources
│   ├── models/                 # Data transfer objects (DTOs)
│   └── repositories/           # Repository implementations
│
├── infrastructure/             # External integrations
│   ├── inference/              # ML inference engines
│   ├── platform/               # Platform channels
│   └── storage/                # File system operations
│
└── features/                   # Feature modules
    ├── model_hub/              # Model browsing & management
    ├── chat/                   # Conversation interface
    ├── vision_agent/           # Screen capture & analysis
    └── settings/               # App settings
```

## Key Components

### 1. Inference Engine Interface

All inference engines must implement this abstract interface:

```dart
abstract class InferenceEngine {
  Future<void> loadModel(String modelPath, ModelConfig config);
  Future<void> unloadModel();
  Stream<String> generate(String prompt, GenerationParams params);
  Future<String> analyzeImage(Uint8List image, String query);
  bool get isLoaded;
  ModelInfo? get loadedModelInfo;
  Stream<InferenceMetrics> get metricsStream;
}
```

### 2. Repository Pattern

```dart
// Domain layer - abstract contract
abstract class ModelRepository {
  Future<List<AIModel>> getAvailableModels();
  Future<AIModel?> getModelById(String id);
  Future<void> downloadModel(AIModel model, {void Function(double)? onProgress});
  Future<void> deleteModel(String modelId);
  Stream<DownloadProgress> get downloadProgressStream;
}

// Data layer - implementation
class ModelRepositoryImpl implements ModelRepository {
  final ModelLocalDataSource _localDataSource;
  final ModelRemoteDataSource _remoteDataSource;
  // Implementation...
}
```

### 3. Use Cases

```dart
class DownloadModelUseCase {
  final ModelRepository _repository;
  final DeviceCapabilityChecker _capabilityChecker;

  Future<Either<Failure, void>> execute(AIModel model) async {
    // 1. Check device compatibility
    // 2. Show warnings if needed
    // 3. Proceed with download
  }
}
```

## Coding Standards

### Naming Conventions
- Classes: `PascalCase` (e.g., `ModelRepository`)
- Files: `snake_case` (e.g., `model_repository.dart`)
- Variables/Functions: `camelCase` (e.g., `loadModel`)
- Constants: `SCREAMING_SNAKE_CASE` for global, `camelCase` for class-level
- Private members: prefix with `_`

### Error Handling
```dart
// Use Either type for operations that can fail
Future<Either<Failure, T>> execute();

// Custom failure types
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class ModelLoadFailure extends Failure { ... }
class InferenceFailure extends Failure { ... }
class StorageFailure extends Failure { ... }
```

### State Management (Riverpod)
```dart
@riverpod
class ActiveModelNotifier extends _$ActiveModelNotifier {
  @override
  AsyncValue<AIModel?> build() => const AsyncValue.data(null);

  Future<void> loadModel(AIModel model) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(inferenceEngineProvider).loadModel(model.localPath!);
      return model;
    });
  }
}
```

## FFI Integration (llama.cpp)

### Native Library Loading
```dart
class LlamaCppEngine implements InferenceEngine {
  late final DynamicLibrary _lib;

  LlamaCppEngine() {
    _lib = Platform.isAndroid
        ? DynamicLibrary.open('libllama.so')
        : DynamicLibrary.open('llama.framework/llama');
  }
}
```

### Platform Channels
```dart
const MethodChannel _channel = MethodChannel('com.pocketpal/inference');

Future<Map<String, dynamic>> getDeviceCapabilities() async {
  return await _channel.invokeMethod('getDeviceCapabilities');
}
```

## Database Schema

### Models Table
| Column | Type | Description |
|--------|------|-------------|
| id | TEXT PK | Unique identifier |
| name | TEXT | Display name |
| type | TEXT | LLM, VISION, MULTIMODAL |
| format | TEXT | GGUF, ONNX, TFLITE |
| parameter_count | INTEGER | Billions of parameters |
| file_size_bytes | INTEGER | Download size |
| required_ram_mb | INTEGER | RAM needed |
| status | TEXT | not_downloaded, downloading, downloaded |
| local_path | TEXT | Path to downloaded model |

## Testing Requirements

- Unit tests for all use cases
- Repository tests with mock data sources
- Integration tests for database operations
- Widget tests for state management

## Commands

When implementing core architecture:

```bash
# Generate code (freezed, riverpod_generator, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Run tests
flutter test test/core/
flutter test test/domain/
flutter test test/data/

# Analyze code
flutter analyze
```

## References

- See `references/clean_architecture.md` for detailed architecture guide
- See `references/inference_integration.md` for ML engine setup
- See `assets/templates/` for boilerplate code templates
