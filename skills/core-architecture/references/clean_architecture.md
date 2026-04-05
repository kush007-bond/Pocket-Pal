# Clean Architecture Guide for Pocket Pal

## Layer Dependencies

```
┌─────────────────────────────────────────────┐
│              Presentation                    │
│         (Widgets, Controllers)               │
├─────────────────────────────────────────────┤
│                    │                         │
│                    ▼                         │
│              Application                     │
│            (Use Cases, DTOs)                 │
├─────────────────────────────────────────────┤
│                    │                         │
│                    ▼                         │
│                Domain                        │
│     (Entities, Repository Interfaces)        │
├─────────────────────────────────────────────┤
│                    ▲                         │
│                    │                         │
│                  Data                        │
│   (Repository Impl, Data Sources, Models)    │
├─────────────────────────────────────────────┤
│                    ▲                         │
│                    │                         │
│             Infrastructure                   │
│    (Database, API, Platform Channels)        │
└─────────────────────────────────────────────┘
```

## Dependency Rule

> Source code dependencies must point only inward, toward higher-level policies.

- Domain layer has NO dependencies on other layers
- Data layer depends only on Domain
- Presentation depends on Domain and Application
- Infrastructure is at the outer edge

## Entity Definition

Entities are pure Dart classes with no framework dependencies:

```dart
// domain/entities/ai_model.dart
class AIModel extends Equatable {
  final String id;
  final String name;
  final ModelType type;
  final int parameterCount;
  final int fileSizeBytes;
  final int requiredRamMb;
  final DownloadStatus status;
  final String? localPath;

  const AIModel({
    required this.id,
    required this.name,
    required this.type,
    required this.parameterCount,
    required this.fileSizeBytes,
    required this.requiredRamMb,
    this.status = DownloadStatus.notDownloaded,
    this.localPath,
  });

  bool get isDownloaded => status == DownloadStatus.downloaded;

  double get sizeInGb => fileSizeBytes / (1024 * 1024 * 1024);

  @override
  List<Object?> get props => [id, name, type, parameterCount, status];
}
```

## Repository Pattern

### Abstract Repository (Domain Layer)

```dart
// domain/repositories/model_repository.dart
abstract class ModelRepository {
  /// Get all models from catalog
  Future<Either<Failure, List<AIModel>>> getAvailableModels();

  /// Get downloaded models only
  Future<Either<Failure, List<AIModel>>> getDownloadedModels();

  /// Download a model with progress tracking
  Future<Either<Failure, void>> downloadModel(
    AIModel model, {
    void Function(double progress)? onProgress,
  });

  /// Delete a downloaded model
  Future<Either<Failure, void>> deleteModel(String modelId);

  /// Stream of download progress updates
  Stream<DownloadProgress> get downloadProgressStream;
}
```

### Concrete Implementation (Data Layer)

```dart
// data/repositories/model_repository_impl.dart
class ModelRepositoryImpl implements ModelRepository {
  final ModelLocalDataSource _localDataSource;
  final ModelRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  ModelRepositoryImpl({
    required ModelLocalDataSource localDataSource,
    required ModelRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<AIModel>>> getAvailableModels() async {
    try {
      // Try to get from cache first
      final cachedModels = await _localDataSource.getCachedModelCatalog();
      if (cachedModels != null && !cachedModels.isStale) {
        return Right(cachedModels.models.map((m) => m.toEntity()).toList());
      }

      // Fetch from remote if online
      if (await _networkInfo.isConnected) {
        final remoteModels = await _remoteDataSource.fetchModelCatalog();
        await _localDataSource.cacheModelCatalog(remoteModels);
        return Right(remoteModels.map((m) => m.toEntity()).toList());
      }

      // Return stale cache if offline
      if (cachedModels != null) {
        return Right(cachedModels.models.map((m) => m.toEntity()).toList());
      }

      return const Left(CacheFailure('No cached data available'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
```

## Use Case Pattern

Each use case represents a single action the user can perform:

```dart
// domain/usecases/download_model_usecase.dart
class DownloadModelUseCase {
  final ModelRepository _modelRepository;
  final DeviceRepository _deviceRepository;
  final SafetyChecker _safetyChecker;

  DownloadModelUseCase({
    required ModelRepository modelRepository,
    required DeviceRepository deviceRepository,
    required SafetyChecker safetyChecker,
  })  : _modelRepository = modelRepository,
        _deviceRepository = deviceRepository,
        _safetyChecker = safetyChecker;

  Future<Either<Failure, DownloadDecision>> execute(AIModel model) async {
    // Step 1: Get device capabilities
    final deviceResult = await _deviceRepository.getDeviceProfile();

    return deviceResult.fold(
      (failure) => Left(failure),
      (device) async {
        // Step 2: Check safety
        final safetyResult = _safetyChecker.checkModelCompatibility(
          model: model,
          device: device,
        );

        return safetyResult.fold(
          (failure) => Left(failure),
          (decision) async {
            if (decision == DownloadDecision.blocked) {
              return Right(decision);
            }

            // Step 3: Proceed with download
            if (decision == DownloadDecision.allowed ||
                decision == DownloadDecision.warningAccepted) {
              await _modelRepository.downloadModel(model);
            }

            return Right(decision);
          },
        );
      },
    );
  }
}
```

## Data Transfer Objects (DTOs)

DTOs handle serialization and conversion between layers:

```dart
// data/models/ai_model_dto.dart
@freezed
class AIModelDto with _$AIModelDto {
  const factory AIModelDto({
    required String id,
    required String name,
    required String description,
    required String type,
    required String format,
    @JsonKey(name: 'parameter_count') required int parameterCount,
    @JsonKey(name: 'file_size_bytes') required int fileSizeBytes,
    @JsonKey(name: 'required_ram_mb') required int requiredRamMb,
    String? quantization,
    @JsonKey(name: 'download_url') required String downloadUrl,
    String? checksum,
    @JsonKey(name: 'knowledge_cutoff') String? knowledgeCutoff,
    List<String>? capabilities,
    List<String>? limitations,
  }) = _AIModelDto;

  factory AIModelDto.fromJson(Map<String, dynamic> json) =>
      _$AIModelDtoFromJson(json);
}

extension AIModelDtoX on AIModelDto {
  AIModel toEntity() => AIModel(
        id: id,
        name: name,
        type: ModelType.fromString(type),
        parameterCount: parameterCount,
        fileSizeBytes: fileSizeBytes,
        requiredRamMb: requiredRamMb,
      );
}
```

## Failure Handling

```dart
// core/errors/failures.dart
sealed class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, [this.code]);

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class ModelLoadFailure extends Failure {
  const ModelLoadFailure(super.message);
}

class InsufficientMemoryFailure extends Failure {
  final int required;
  final int available;

  const InsufficientMemoryFailure({
    required this.required,
    required this.available,
  }) : super('Insufficient memory: requires ${required}MB, available ${available}MB');
}

class ThermalThrottleFailure extends Failure {
  const ThermalThrottleFailure() : super('Device overheating, inference paused');
}
```

## Dependency Injection with Riverpod

```dart
// core/providers/repository_providers.dart
@riverpod
ModelRepository modelRepository(ModelRepositoryRef ref) {
  return ModelRepositoryImpl(
    localDataSource: ref.watch(modelLocalDataSourceProvider),
    remoteDataSource: ref.watch(modelRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
}

@riverpod
DownloadModelUseCase downloadModelUseCase(DownloadModelUseCaseRef ref) {
  return DownloadModelUseCase(
    modelRepository: ref.watch(modelRepositoryProvider),
    deviceRepository: ref.watch(deviceRepositoryProvider),
    safetyChecker: ref.watch(safetyCheckerProvider),
  );
}
```
