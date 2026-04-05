# Model Management Skill

<skill>
name: model-management
description: AI model discovery, downloading, storage, safety validation, and lifecycle management
version: 1.0.0
author: Pocket Pal Team
tags: [models, download, storage, safety, gguf, onnx, validation]
</skill>

## Overview

This skill handles the complete lifecycle of AI models in Pocket Pal:
- Model catalog browsing and discovery
- Compatibility checking and safety validation
- Download management with resume support
- Local storage and organization
- Model loading/unloading coordination
- Cleanup and space management

## Model Safety System

### Device Tier Classification

```dart
enum DeviceTier {
  entry,   // 4GB RAM - Max 1B params
  mid,     // 6-8GB RAM - Max 3B params
  high,    // 8-12GB RAM - Max 7B params
  ultra,   // 12GB+ RAM - Max 13B params
}

class DeviceTierClassifier {
  static DeviceTier classify(int totalRamMb) {
    if (totalRamMb >= 12000) return DeviceTier.ultra;
    if (totalRamMb >= 8000) return DeviceTier.high;
    if (totalRamMb >= 6000) return DeviceTier.mid;
    return DeviceTier.entry;
  }

  static int maxParametersBillions(DeviceTier tier) {
    return switch (tier) {
      DeviceTier.entry => 1,
      DeviceTier.mid => 3,
      DeviceTier.high => 7,
      DeviceTier.ultra => 13,
    };
  }

  static int maxModelSizeMb(DeviceTier tier) {
    return switch (tier) {
      DeviceTier.entry => 1024,   // 1GB
      DeviceTier.mid => 2560,     // 2.5GB
      DeviceTier.high => 5120,    // 5GB
      DeviceTier.ultra => 8192,   // 8GB
    };
  }
}
```

### Safety Check Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                    Model Safety Check Flow                       │
└─────────────────────────────────────────────────────────────────┘

User selects model
        │
        ▼
┌───────────────────┐
│  Get Device Info  │
│  - Total RAM      │
│  - Available RAM  │
│  - Device Tier    │
│  - Thermal State  │
└─────────┬─────────┘
          │
          ▼
┌───────────────────┐
│  Compare Model    │
│  Requirements     │
│  - Param count    │
│  - RAM needed     │
│  - Storage needed │
└─────────┬─────────┘
          │
          ▼
┌───────────────────────────────────────────────────────┐
│                   Decision Matrix                      │
├───────────────────────────────────────────────────────┤
│                                                        │
│  Model Params ≤ Device Max AND RAM Available?         │
│           │                                            │
│     ┌─────┴─────┐                                     │
│     │           │                                     │
│    YES          NO                                    │
│     │           │                                     │
│     ▼           ▼                                     │
│  ┌──────┐   Model Params > Device Max × 1.5?         │
│  │ALLOW │         │                                   │
│  └──────┘   ┌─────┴─────┐                            │
│             │           │                             │
│            YES          NO                            │
│             │           │                             │
│             ▼           ▼                             │
│         ┌──────┐    ┌──────┐                         │
│         │BLOCK │    │ WARN │                         │
│         └──────┘    └──────┘                         │
│                                                        │
└───────────────────────────────────────────────────────┘
```

### Safety Checker Implementation

```dart
class ModelSafetyChecker {
  final DeviceInfoService _deviceInfo;

  Future<SafetyCheckResult> checkModel(AIModel model) async {
    final device = await _deviceInfo.getDeviceProfile();

    // Check 1: Hard block for extremely large models
    if (model.parameterCount > device.maxRecommendedParams * 1.5) {
      return SafetyCheckResult.blocked(
        reason: 'Model too large for this device',
        details: BlockedDetails(
          modelParams: model.parameterCount,
          deviceMaxParams: device.maxRecommendedParams,
          recommendation: 'Choose a smaller model (${device.maxRecommendedParams}B or less)',
        ),
      );
    }

    // Check 2: Warning for borderline models
    if (model.parameterCount > device.maxRecommendedParams) {
      return SafetyCheckResult.warning(
        warnings: [
          Warning(
            type: WarningType.performance,
            message: 'This model may run slowly on your device',
            severity: WarningSeverity.medium,
          ),
          Warning(
            type: WarningType.thermal,
            message: 'Extended use may cause device heating',
            severity: WarningSeverity.medium,
          ),
        ],
      );
    }

    // Check 3: Warning for insufficient available RAM
    final availableRam = await _deviceInfo.getAvailableMemory();
    if (model.requiredRamMb > availableRam - 500) {
      return SafetyCheckResult.warning(
        warnings: [
          Warning(
            type: WarningType.memory,
            message: 'Close other apps before loading this model',
            severity: WarningSeverity.low,
          ),
        ],
      );
    }

    // Check 4: Storage space
    final availableStorage = await _deviceInfo.getAvailableStorage();
    if (model.fileSizeBytes > availableStorage) {
      return SafetyCheckResult.blocked(
        reason: 'Insufficient storage space',
        details: BlockedDetails(
          required: model.fileSizeBytes,
          available: availableStorage,
          recommendation: 'Free up ${_formatBytes(model.fileSizeBytes - availableStorage)} of storage',
        ),
      );
    }

    return SafetyCheckResult.allowed();
  }
}
```

### Warning Dialog Content

```dart
class ModelWarningDialog extends StatelessWidget {
  final AIModel model;
  final List<Warning> warnings;
  final VoidCallback onProceed;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.warning),
          SizedBox(width: Spacing.sm),
          Text('Before You Download'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${model.name} (${model.parameterCount}B parameters)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: Spacing.md),

          // Warnings list
          ...warnings.map((w) => _WarningTile(warning: w)),

          SizedBox(height: Spacing.md),

          // Limitations reminder
          Container(
            padding: EdgeInsets.all(Spacing.sm),
            decoration: BoxDecoration(
              color: AppColors.infoLight,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Remember:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('• This AI has no internet access'),
                Text('• Information may be outdated'),
                Text('• Always verify important facts'),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onCancel,
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: onProceed,
          child: Text('Download Anyway'),
        ),
      ],
    );
  }
}
```

## Model Catalog

### Catalog Structure

```json
{
  "version": "1.0.0",
  "updated_at": "2024-01-15T00:00:00Z",
  "models": [
    {
      "id": "llama-3.2-3b-q4",
      "name": "Llama 3.2 3B",
      "description": "General purpose language model, good balance of speed and capability",
      "type": "LLM",
      "format": "GGUF",
      "parameter_count": 3,
      "file_size_bytes": 2147483648,
      "required_ram_mb": 4096,
      "quantization": "Q4_K_M",
      "download_url": "https://huggingface.co/.../model.gguf",
      "checksum": "sha256:abc123...",
      "knowledge_cutoff": "2024-03",
      "capabilities": [
        "General conversation",
        "Code assistance",
        "Writing help",
        "Q&A"
      ],
      "limitations": [
        "No real-time information",
        "No image understanding",
        "May make factual errors"
      ],
      "recommended_tier": "mid",
      "tags": ["general", "fast", "popular"]
    },
    {
      "id": "llava-1.5-7b-q4",
      "name": "LLaVA 1.5 7B",
      "description": "Vision-language model that can understand images and text",
      "type": "MULTIMODAL",
      "format": "GGUF",
      "parameter_count": 7,
      "file_size_bytes": 4831838208,
      "required_ram_mb": 8192,
      "quantization": "Q4_K_M",
      "download_url": "https://huggingface.co/.../model.gguf",
      "checksum": "sha256:def456...",
      "knowledge_cutoff": "2024-01",
      "capabilities": [
        "Image understanding",
        "Visual Q&A",
        "Screen analysis",
        "OCR"
      ],
      "limitations": [
        "No real-time information",
        "Slower than text-only models",
        "Requires more memory"
      ],
      "recommended_tier": "high",
      "tags": ["vision", "multimodal", "screen-reader"]
    }
  ]
}
```

### Curated Model List

| Model | Type | Params | Size | Min Tier | Use Case |
|-------|------|--------|------|----------|----------|
| Phi-3 Mini | LLM | 3.8B | 1.8GB | Entry | Fast general chat |
| Llama 3.2 3B | LLM | 3B | 2.0GB | Mid | Balanced performance |
| Mistral 7B | LLM | 7B | 4.0GB | High | High quality responses |
| LLaVA 1.5 7B | Multimodal | 7B | 4.8GB | High | Vision + Language |
| MobileVLM | Vision | 3B | 2.5GB | Mid | Lightweight vision |
| Qwen2 1.5B | LLM | 1.5B | 1.0GB | Entry | Ultra-fast responses |

## Download Manager

### Features
- Resume interrupted downloads
- Background downloading
- Progress tracking
- Checksum verification
- Concurrent download limiting

### Implementation

```dart
class ModelDownloadManager {
  final Dio _dio;
  final ModelStorageService _storage;
  final _downloadProgress = BehaviorSubject<Map<String, DownloadProgress>>();

  Stream<Map<String, DownloadProgress>> get progressStream =>
      _downloadProgress.stream;

  Future<void> downloadModel(
    AIModel model, {
    CancelToken? cancelToken,
  }) async {
    final tempPath = await _storage.getTempPath(model.id);
    final finalPath = await _storage.getModelPath(model.id);

    // Check for existing partial download
    final existingBytes = await _getExistingBytes(tempPath);

    try {
      _updateProgress(model.id, DownloadProgress(
        modelId: model.id,
        status: DownloadStatus.downloading,
        downloadedBytes: existingBytes,
        totalBytes: model.fileSizeBytes,
      ));

      await _dio.download(
        model.downloadUrl,
        tempPath,
        cancelToken: cancelToken,
        options: Options(
          headers: existingBytes > 0
              ? {'Range': 'bytes=$existingBytes-'}
              : null,
        ),
        onReceiveProgress: (received, total) {
          final actualReceived = existingBytes + received;
          final actualTotal = existingBytes + total;

          _updateProgress(model.id, DownloadProgress(
            modelId: model.id,
            status: DownloadStatus.downloading,
            downloadedBytes: actualReceived,
            totalBytes: actualTotal,
            speed: _calculateSpeed(actualReceived),
          ));
        },
      );

      // Verify checksum
      _updateProgress(model.id, DownloadProgress(
        modelId: model.id,
        status: DownloadStatus.verifying,
      ));

      final isValid = await _verifyChecksum(tempPath, model.checksum);
      if (!isValid) {
        await File(tempPath).delete();
        throw DownloadException('Checksum verification failed');
      }

      // Move to final location
      await File(tempPath).rename(finalPath);

      _updateProgress(model.id, DownloadProgress(
        modelId: model.id,
        status: DownloadStatus.completed,
        localPath: finalPath,
      ));
    } catch (e) {
      if (e is DioException && e.type == DioExceptionType.cancel) {
        _updateProgress(model.id, DownloadProgress(
          modelId: model.id,
          status: DownloadStatus.paused,
          downloadedBytes: await _getExistingBytes(tempPath),
          totalBytes: model.fileSizeBytes,
        ));
      } else {
        _updateProgress(model.id, DownloadProgress(
          modelId: model.id,
          status: DownloadStatus.failed,
          error: e.toString(),
        ));
        rethrow;
      }
    }
  }

  Future<bool> _verifyChecksum(String filePath, String? expectedChecksum) async {
    if (expectedChecksum == null) return true;

    final file = File(filePath);
    final bytes = await file.readAsBytes();
    final digest = sha256.convert(bytes);

    return 'sha256:$digest' == expectedChecksum;
  }
}
```

## Model Storage

### Directory Structure

```
/data/data/com.pocketpal/files/models/
├── catalog.json              # Cached model catalog
├── llama-3.2-3b-q4/
│   ├── model.gguf            # The actual model file
│   ├── metadata.json         # Model metadata
│   └── config.json           # User preferences for this model
├── llava-1.5-7b-q4/
│   ├── model.gguf
│   ├── metadata.json
│   └── config.json
└── .downloads/               # Temp folder for in-progress downloads
    └── phi-3-mini.gguf.part
```

### Storage Service

```dart
class ModelStorageService {
  final String _basePath;
  late final Directory _modelsDir;
  late final Directory _downloadsDir;

  Future<void> init() async {
    _modelsDir = Directory(_basePath);
    _downloadsDir = Directory('$_basePath/.downloads');

    await _modelsDir.create(recursive: true);
    await _downloadsDir.create(recursive: true);
  }

  Future<List<DownloadedModel>> getDownloadedModels() async {
    final models = <DownloadedModel>[];

    await for (final entity in _modelsDir.list()) {
      if (entity is Directory && !entity.path.endsWith('.downloads')) {
        final metadataFile = File('${entity.path}/metadata.json');
        if (await metadataFile.exists()) {
          final json = jsonDecode(await metadataFile.readAsString());
          models.add(DownloadedModel.fromJson(json));
        }
      }
    }

    return models;
  }

  Future<int> getTotalStorageUsed() async {
    int total = 0;
    await for (final entity in _modelsDir.list(recursive: true)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  Future<void> deleteModel(String modelId) async {
    final modelDir = Directory('$_basePath/$modelId');
    if (await modelDir.exists()) {
      await modelDir.delete(recursive: true);
    }
  }

  Future<void> cleanupPartialDownloads() async {
    await for (final entity in _downloadsDir.list()) {
      if (entity is File) {
        // Delete partial downloads older than 7 days
        final stat = await entity.stat();
        if (DateTime.now().difference(stat.modified).inDays > 7) {
          await entity.delete();
        }
      }
    }
  }
}
```

## Limitations Display

### Always Show These Warnings

```dart
class ModelLimitationsBanner extends StatelessWidget {
  final AIModel model;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Spacing.md),
      padding: EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.warningDark),
              SizedBox(width: Spacing.sm),
              Text(
                'Important Limitations',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.warningDark,
                ),
              ),
            ],
          ),
          SizedBox(height: Spacing.sm),
          _LimitationItem(
            icon: Icons.wifi_off,
            text: 'No internet access - cannot look up current information',
          ),
          _LimitationItem(
            icon: Icons.calendar_today,
            text: 'Knowledge cutoff: ${model.knowledgeCutoff ?? "Unknown"}',
          ),
          _LimitationItem(
            icon: Icons.warning_amber,
            text: 'May generate incorrect or outdated information',
          ),
          if (model.type != ModelType.multimodal)
            _LimitationItem(
              icon: Icons.image_not_supported,
              text: 'Cannot understand images or screenshots',
            ),
        ],
      ),
    );
  }
}
```

## Testing Checklist

- [ ] Safety checker blocks models exceeding 1.5x device capacity
- [ ] Safety checker warns for borderline models
- [ ] Downloads resume after interruption
- [ ] Checksum verification catches corrupted downloads
- [ ] Storage cleanup removes old partial downloads
- [ ] Model deletion frees correct amount of space
- [ ] Catalog caching works offline
- [ ] Limitations banner displays on all model pages
