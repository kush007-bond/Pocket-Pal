# System Architecture Document
# Pocket Pal - On-Device AI Assistant

## 1. High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              POCKET PAL APP                                  │
├─────────────────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                        PRESENTATION LAYER                            │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌─────────────┐ │   │
│  │  │  Model Hub   │ │   Chat UI    │ │ Vision Agent │ │  Settings   │ │   │
│  │  │   Screen     │ │   Screen     │ │   Overlay    │ │   Screen    │ │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘ └─────────────┘ │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                    │                                         │
│  ┌─────────────────────────────────▼───────────────────────────────────┐   │
│  │                        APPLICATION LAYER                             │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌─────────────┐ │   │
│  │  │    Model     │ │    Chat      │ │   Vision     │ │   Device    │ │   │
│  │  │  Controller  │ │  Controller  │ │  Controller  │ │  Controller │ │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘ └─────────────┘ │   │
│  │  ┌──────────────────────────────────────────────────────────────┐   │   │
│  │  │                    State Management (Riverpod)                │   │   │
│  │  └──────────────────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                    │                                         │
│  ┌─────────────────────────────────▼───────────────────────────────────┐   │
│  │                         DOMAIN LAYER                                 │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌─────────────┐ │   │
│  │  │    Model     │ │ Conversation │ │    Vision    │ │   Device    │ │   │
│  │  │   UseCases   │ │   UseCases   │ │   UseCases   │ │   UseCases  │ │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘ └─────────────┘ │   │
│  │  ┌──────────────────────────────────────────────────────────────┐   │   │
│  │  │                      Entity Models                            │   │   │
│  │  └──────────────────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                    │                                         │
│  ┌─────────────────────────────────▼───────────────────────────────────┐   │
│  │                      INFRASTRUCTURE LAYER                            │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌─────────────┐ │   │
│  │  │   Model      │ │  Inference   │ │   Screen     │ │   Local     │ │   │
│  │  │ Repository   │ │   Engine     │ │   Capture    │ │   Storage   │ │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘ └─────────────┘ │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                    │                                         │
├────────────────────────────────────┼────────────────────────────────────────┤
│                     PLATFORM LAYER │                                         │
│  ┌─────────────────────────────────▼───────────────────────────────────┐   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌─────────────┐ │   │
│  │  │  llama.cpp   │ │    ONNX      │ │   TFLite     │ │   CoreML    │ │   │
│  │  │   (FFI)      │ │   Runtime    │ │   Runtime    │ │   (iOS)     │ │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘ └─────────────┘ │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐                 │   │
│  │  │   Media      │ │   Device     │ │    File      │                 │   │
│  │  │ Projection   │ │    Info      │ │   System     │                 │   │
│  │  └──────────────┘ └──────────────┘ └──────────────┘                 │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Layer Descriptions

### 2.1 Presentation Layer
Handles all UI components and user interactions.

| Component | Responsibility |
|-----------|---------------|
| Model Hub Screen | Browse, search, download models |
| Chat UI Screen | Conversation interface with AI |
| Vision Agent Overlay | Floating button and screen capture UI |
| Settings Screen | App configuration, limits, preferences |

### 2.2 Application Layer
Orchestrates business logic and manages application state.

| Component | Responsibility |
|-----------|---------------|
| Model Controller | Model lifecycle management |
| Chat Controller | Conversation flow management |
| Vision Controller | Screen capture orchestration |
| Device Controller | Hardware monitoring and limits |
| State Management | Riverpod providers for reactive state |

### 2.3 Domain Layer
Contains business logic and domain entities.

| Component | Responsibility |
|-----------|---------------|
| Model UseCases | Download, validate, delete models |
| Conversation UseCases | Message handling, context management |
| Vision UseCases | Image analysis, OCR, understanding |
| Device UseCases | Capability checks, thermal management |
| Entity Models | AIModel, Message, DeviceProfile, etc. |

### 2.4 Infrastructure Layer
Handles external integrations and data persistence.

| Component | Responsibility |
|-----------|---------------|
| Model Repository | Model storage, metadata management |
| Inference Engine | Unified interface for all ML runtimes |
| Screen Capture | Platform-specific screen capture |
| Local Storage | SQLite, SharedPreferences, File I/O |

### 2.5 Platform Layer
Native code bridges and ML runtime integrations.

| Component | Platform | Purpose |
|-----------|----------|---------|
| llama.cpp | Both | LLM inference via FFI |
| ONNX Runtime | Both | Cross-platform ML inference |
| TFLite | Both | TensorFlow Lite models |
| CoreML | iOS only | Apple-optimized inference |
| MediaProjection | Android | Screen capture API |
| ReplayKit | iOS | Screen capture API |

---

## 3. Core Component Architecture

### 3.1 Inference Engine Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      InferenceEngine                             │
│                    (Abstract Interface)                          │
├─────────────────────────────────────────────────────────────────┤
│  + loadModel(path: String): Future<void>                        │
│  + unloadModel(): Future<void>                                  │
│  + generate(prompt: String, params: GenParams): Stream<Token>   │
│  + analyzeImage(image: Uint8List, query: String): Future<String>│
│  + getModelInfo(): ModelInfo                                    │
│  + isLoaded: bool                                               │
└─────────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
┌───────────────┐     ┌───────────────┐     ┌───────────────┐
│  LlamaCpp     │     │    ONNX       │     │   TFLite      │
│   Engine      │     │   Engine      │     │   Engine      │
├───────────────┤     ├───────────────┤     ├───────────────┤
│ - GGUF models │     │ - ONNX models │     │ - TFLite      │
│ - LLM focus   │     │ - Vision      │     │ - Lightweight │
│ - Quantized   │     │ - Multimodal  │     │ - Optimized   │
└───────────────┘     └───────────────┘     └───────────────┘
```

### 3.2 Vision Agent Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Vision Agent Flow                         │
└─────────────────────────────────────────────────────────────────┘

  User Activates     Screen Capture      Image Processing
  ┌──────────┐      ┌──────────────┐    ┌───────────────┐
  │ Floating │──────│   Platform   │────│   Preprocess  │
  │  Button  │      │   Capture    │    │   & Resize    │
  └──────────┘      └──────────────┘    └───────────────┘
                                               │
                                               ▼
                                        ┌───────────────┐
  Response to User    LLM Processing    │  Vision Model │
  ┌──────────┐      ┌──────────────┐    │   Analysis    │
  │  Chat    │◄─────│   Generate   │◄───│ (OCR, Scene)  │
  │  Bubble  │      │   Response   │    └───────────────┘
  └──────────┘      └──────────────┘           │
                           ▲                   │
                           │                   ▼
                    ┌──────────────┐    ┌───────────────┐
                    │ User Query + │◄───│   Context     │
                    │ Screen Context│    │   Builder     │
                    └──────────────┘    └───────────────┘
```

### 3.3 Model Safety System

```
┌─────────────────────────────────────────────────────────────────┐
│                    Model Safety Pipeline                         │
└─────────────────────────────────────────────────────────────────┘

  Model Selected     Device Analysis     Compatibility Check
  ┌──────────┐      ┌──────────────┐    ┌───────────────┐
  │  Model   │──────│  Get Device  │────│   Compare     │
  │ Metadata │      │  Capabilities│    │  Requirements │
  └──────────┘      └──────────────┘    └───────────────┘
                                               │
                    ┌──────────────────────────┼──────────────┐
                    │                          │              │
                    ▼                          ▼              ▼
             ┌───────────┐            ┌───────────┐   ┌───────────┐
             │   ALLOW   │            │   WARN    │   │   BLOCK   │
             │ Proceed   │            │ Show Risks│   │ Too Large │
             └───────────┘            └───────────┘   └───────────┘
                    │                       │              │
                    │                       ▼              ▼
                    │               ┌───────────────────────────┐
                    │               │     Warning Dialog         │
                    │               │ - Performance impact       │
                    │               │ - Battery drain estimate   │
                    │               │ - Thermal risk level       │
                    │               │ - Storage requirements     │
                    │               │ [Cancel] [Proceed Anyway]  │
                    │               └───────────────────────────┘
                    │                          │
                    └──────────────────────────┼──────────────────┐
                                               ▼                  │
                                       ┌───────────────┐          │
                                       │   Download    │◄─────────┘
                                       │    Model      │
                                       └───────────────┘
```

---

## 4. Data Models

### 4.1 Core Entities

```dart
// AI Model Entity
class AIModel {
  final String id;
  final String name;
  final String description;
  final ModelType type;           // LLM, VISION, MULTIMODAL
  final ModelFormat format;       // GGUF, ONNX, TFLITE
  final int parameterCount;       // in billions
  final int fileSizeBytes;
  final int requiredRamMb;
  final String quantization;      // Q4_K_M, Q5_K_S, etc.
  final String downloadUrl;
  final String checksum;
  final DateTime knowledgeCutoff;
  final List<String> capabilities;
  final List<String> limitations;
  final DownloadStatus status;
  final double downloadProgress;
  final String? localPath;
}

// Device Profile Entity
class DeviceProfile {
  final String deviceModel;
  final String platform;          // android, ios
  final int totalRamMb;
  final int availableRamMb;
  final int totalStorageMb;
  final int availableStorageMb;
  final String cpuArchitecture;
  final int cpuCores;
  final bool hasGpu;
  final String? gpuModel;
  final bool hasNpu;
  final DeviceTier tier;          // ENTRY, MID, HIGH, ULTRA
  final int maxRecommendedParams; // in billions
}

// Conversation Entity
class Conversation {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String modelId;
  final List<Message> messages;
}

// Message Entity
class Message {
  final String id;
  final String conversationId;
  final MessageRole role;         // USER, ASSISTANT, SYSTEM
  final String content;
  final DateTime timestamp;
  final ScreenCapture? screenContext;
  final MessageStatus status;
}

// Screen Capture Entity
class ScreenCapture {
  final String id;
  final DateTime capturedAt;
  final String? extractedText;
  final String? sceneDescription;
  final String? activeApp;
  final Uint8List? thumbnail;
}
```

### 4.2 Enumerations

```dart
enum ModelType { LLM, VISION, MULTIMODAL, EMBEDDING }
enum ModelFormat { GGUF, ONNX, TFLITE, COREML }
enum DownloadStatus { NOT_DOWNLOADED, DOWNLOADING, DOWNLOADED, FAILED }
enum DeviceTier { ENTRY, MID, HIGH, ULTRA }
enum MessageRole { USER, ASSISTANT, SYSTEM }
enum MessageStatus { SENDING, SENT, GENERATING, COMPLETE, ERROR }
```

---

## 5. State Management

### 5.1 Riverpod Providers Structure

```dart
// Device State
@riverpod
class DeviceProfileNotifier extends _$DeviceProfileNotifier {
  Future<DeviceProfile> build() => ref.read(deviceRepository).getProfile();
}

// Models State
@riverpod
class ModelsNotifier extends _$ModelsNotifier {
  Future<List<AIModel>> build() => ref.read(modelRepository).getAllModels();
}

// Active Model State
@riverpod
class ActiveModelNotifier extends _$ActiveModelNotifier {
  AIModel? build() => null;
  Future<void> loadModel(AIModel model) async { ... }
  Future<void> unloadModel() async { ... }
}

// Chat State
@riverpod
class ChatNotifier extends _$ChatNotifier {
  List<Message> build() => [];
  Future<void> sendMessage(String content, ScreenCapture? screen) async { ... }
}

// Vision Agent State
@riverpod
class VisionAgentNotifier extends _$VisionAgentNotifier {
  VisionAgentState build() => VisionAgentState.idle;
  Future<void> captureAndAnalyze(String query) async { ... }
}
```

---

## 6. Platform Integrations

### 6.1 Native Method Channels

```dart
// Inference Channel
const inferenceChannel = MethodChannel('com.pocketpal/inference');
// Methods: loadModel, unloadModel, generate, getMemoryUsage

// Screen Capture Channel
const screenCaptureChannel = MethodChannel('com.pocketpal/screen_capture');
// Methods: requestPermission, startCapture, stopCapture, getLatestFrame

// Device Info Channel
const deviceInfoChannel = MethodChannel('com.pocketpal/device_info');
// Methods: getDeviceProfile, getThermalState, getBatteryInfo
```

### 6.2 FFI Bindings (llama.cpp)

```dart
// Native library bindings
final class LlamaCppBindings {
  final DynamicLibrary _lib;

  // Core functions
  late final llama_model_load = _lib.lookupFunction<...>('llama_load_model_from_file');
  late final llama_context_create = _lib.lookupFunction<...>('llama_new_context_with_model');
  late final llama_generate = _lib.lookupFunction<...>('llama_generate');
  late final llama_free = _lib.lookupFunction<...>('llama_free');
}
```

---

## 7. Security Architecture

### 7.1 Data Protection

```
┌─────────────────────────────────────────────────────────────────┐
│                     Security Boundaries                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   ┌──────────────────────────────────────────────────────────┐  │
│   │                    App Sandbox                            │  │
│   │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐   │  │
│   │  │  Encrypted  │  │   Secure    │  │   In-Memory     │   │  │
│   │  │  Storage    │  │   Prefs     │  │   Only Screen   │   │  │
│   │  │  (SQLite)   │  │             │  │   Captures      │   │  │
│   │  └─────────────┘  └─────────────┘  └─────────────────┘   │  │
│   │                                                           │  │
│   │  ┌──────────────────────────────────────────────────┐    │  │
│   │  │              Model Execution Sandbox              │    │  │
│   │  │  - No network access during inference             │    │  │
│   │  │  - Memory limits enforced                         │    │  │
│   │  │  - CPU throttling on thermal events               │    │  │
│   │  └──────────────────────────────────────────────────┘    │  │
│   └──────────────────────────────────────────────────────────┘  │
│                                                                  │
│   NO DATA LEAVES DEVICE (except model downloads from CDN)       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### 7.2 Permission Model

| Permission | Purpose | When Requested |
|------------|---------|----------------|
| FOREGROUND_SERVICE | Keep inference running | First model load |
| MEDIA_PROJECTION | Screen capture | Vision agent activation |
| STORAGE | Model storage | First model download |
| NOTIFICATIONS | Background status | First model download |

---

## 8. Performance Considerations

### 8.1 Memory Management

```dart
class MemoryManager {
  static const int SAFETY_MARGIN_MB = 500;

  Future<bool> canLoadModel(AIModel model) async {
    final available = await getAvailableMemory();
    final required = model.requiredRamMb + SAFETY_MARGIN_MB;
    return available >= required;
  }

  Future<void> optimizeForInference() async {
    // Trigger GC
    // Release cached images
    // Compact SQLite
  }
}
```

### 8.2 Thermal Management

```dart
class ThermalManager {
  Stream<ThermalState> get thermalStateStream;

  void onThermalStateChanged(ThermalState state) {
    switch (state) {
      case ThermalState.nominal:
        // Full speed inference
        break;
      case ThermalState.fair:
        // Reduce batch size
        break;
      case ThermalState.serious:
        // Pause inference, notify user
        break;
      case ThermalState.critical:
        // Unload model immediately
        break;
    }
  }
}
```

---

## 9. Offline-First Design

### 9.1 Model Repository Sync

```
┌─────────────────────────────────────────────────────────────────┐
│                    Model Catalog Sync                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   Remote Catalog (CDN)          Local Cache                      │
│   ┌─────────────────┐          ┌─────────────────┐              │
│   │  models.json    │  ──────► │  models.json    │              │
│   │  (Latest)       │  Sync    │  (Cached)       │              │
│   └─────────────────┘          └─────────────────┘              │
│                                        │                         │
│                                        ▼                         │
│                                ┌─────────────────┐              │
│                                │  Local SQLite   │              │
│                                │  Model Metadata │              │
│                                └─────────────────┘              │
│                                                                  │
│   - App works fully offline after initial sync                   │
│   - Model downloads resume after network loss                    │
│   - Downloaded models never require internet                     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 10. Testing Strategy

### 10.1 Testing Pyramid

```
              ┌───────────────┐
              │  E2E Tests    │  (5%)
              │  Integration  │
              └───────┬───────┘
                      │
         ┌────────────┴────────────┐
         │    Widget Tests         │  (25%)
         │    Component Tests      │
         └────────────┬────────────┘
                      │
    ┌─────────────────┴─────────────────┐
    │         Unit Tests                 │  (70%)
    │  UseCases, Repositories, Utils     │
    └────────────────────────────────────┘
```

### 10.2 Key Test Scenarios

| Category | Test Case |
|----------|-----------|
| Model Safety | Block oversized model download |
| Model Safety | Warn on marginal compatibility |
| Inference | Successful generation with various models |
| Inference | Graceful handling of OOM |
| Vision | Screen capture permission flow |
| Vision | Image analysis accuracy |
| Thermal | Throttle on overheating |
| Offline | Function without network |
