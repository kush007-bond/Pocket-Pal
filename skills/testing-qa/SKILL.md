# Testing & Quality Assurance Skill

<skill>
name: testing-qa
description: Testing strategies, QA automation, and quality assurance for Pocket Pal Flutter application
version: 1.0.0
author: Pocket Pal Team
tags: [testing, qa, unit-tests, widget-tests, integration-tests, flutter-test]
</skill>

## Overview

This skill covers comprehensive testing and quality assurance:
- Unit testing for business logic
- Widget testing for UI components
- Integration testing for end-to-end flows
- Performance testing for inference
- Accessibility testing
- Test automation and CI/CD

## Testing Pyramid

```
                    ┌───────────────────┐
                    │    E2E Tests      │  5%
                    │   (Slow, Flaky)   │
                    └─────────┬─────────┘
                              │
              ┌───────────────┴───────────────┐
              │        Widget Tests           │  25%
              │    (Component Behavior)       │
              └───────────────┬───────────────┘
                              │
    ┌─────────────────────────┴─────────────────────────┐
    │                   Unit Tests                       │  70%
    │     (Fast, Reliable, Business Logic)              │
    └───────────────────────────────────────────────────┘
```

## Directory Structure

```
test/
├── unit/
│   ├── domain/
│   │   ├── entities/
│   │   └── usecases/
│   ├── data/
│   │   ├── models/
│   │   └── repositories/
│   └── core/
│       ├── services/
│       └── utils/
├── widget/
│   ├── features/
│   │   ├── model_hub/
│   │   ├── chat/
│   │   ├── vision_agent/
│   │   └── settings/
│   └── core/
│       └── widgets/
├── integration/
│   ├── model_download_test.dart
│   ├── chat_flow_test.dart
│   └── vision_capture_test.dart
├── fixtures/
│   ├── models/
│   │   └── sample_model.json
│   └── images/
│       └── test_screenshot.png
├── mocks/
│   ├── mock_repositories.dart
│   ├── mock_services.dart
│   └── mock_providers.dart
└── helpers/
    ├── test_helpers.dart
    ├── pump_app.dart
    └── golden_helpers.dart
```

## Unit Testing

### Use Case Tests

```dart
// test/unit/domain/usecases/download_model_usecase_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

class MockModelRepository extends Mock implements ModelRepository {}
class MockDeviceRepository extends Mock implements DeviceRepository {}
class MockSafetyChecker extends Mock implements SafetyChecker {}

void main() {
  late DownloadModelUseCase useCase;
  late MockModelRepository mockModelRepository;
  late MockDeviceRepository mockDeviceRepository;
  late MockSafetyChecker mockSafetyChecker;

  setUp(() {
    mockModelRepository = MockModelRepository();
    mockDeviceRepository = MockDeviceRepository();
    mockSafetyChecker = MockSafetyChecker();

    useCase = DownloadModelUseCase(
      modelRepository: mockModelRepository,
      deviceRepository: mockDeviceRepository,
      safetyChecker: mockSafetyChecker,
    );
  });

  group('DownloadModelUseCase', () {
    final testModel = AIModel(
      id: 'test-model',
      name: 'Test Model',
      parameterCount: 3,
      fileSizeBytes: 2000000000,
      requiredRamMb: 4000,
    );

    final testDevice = DeviceProfile(
      totalRamMb: 8000,
      availableRamMb: 6000,
      tier: DeviceTier.high,
      maxRecommendedParams: 7,
    );

    test('should download model when safety check passes', () async {
      // Arrange
      when(() => mockDeviceRepository.getDeviceProfile())
          .thenAnswer((_) async => Right(testDevice));

      when(() => mockSafetyChecker.checkModelCompatibility(
            model: testModel,
            device: testDevice,
          )).thenReturn(Right(SafetyCheckResult.allowed()));

      when(() => mockModelRepository.downloadModel(testModel))
          .thenAnswer((_) async => const Right(null));

      // Act
      final result = await useCase.execute(testModel);

      // Assert
      expect(result.isRight(), true);
      verify(() => mockModelRepository.downloadModel(testModel)).called(1);
    });

    test('should return blocked when model too large', () async {
      // Arrange
      final largeModel = testModel.copyWith(parameterCount: 20);

      when(() => mockDeviceRepository.getDeviceProfile())
          .thenAnswer((_) async => Right(testDevice));

      when(() => mockSafetyChecker.checkModelCompatibility(
            model: largeModel,
            device: testDevice,
          )).thenReturn(Right(SafetyCheckResult.blocked(
            reason: 'Model too large',
          )));

      // Act
      final result = await useCase.execute(largeModel);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return SafetyCheckResult'),
        (decision) {
          expect(decision, isA<SafetyCheckResult>());
          expect(decision.isBlocked, true);
        },
      );
      verifyNever(() => mockModelRepository.downloadModel(any()));
    });

    test('should return warning for borderline models', () async {
      // Arrange
      final borderlineModel = testModel.copyWith(parameterCount: 8);

      when(() => mockDeviceRepository.getDeviceProfile())
          .thenAnswer((_) async => Right(testDevice));

      when(() => mockSafetyChecker.checkModelCompatibility(
            model: borderlineModel,
            device: testDevice,
          )).thenReturn(Right(SafetyCheckResult.warning(
            warnings: [Warning(type: WarningType.performance)],
          )));

      // Act
      final result = await useCase.execute(borderlineModel);

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return SafetyCheckResult'),
        (decision) {
          expect(decision.hasWarnings, true);
        },
      );
    });
  });
}
```

### Repository Tests

```dart
// test/unit/data/repositories/model_repository_impl_test.dart
void main() {
  late ModelRepositoryImpl repository;
  late MockModelLocalDataSource mockLocalDataSource;
  late MockModelRemoteDataSource mockRemoteDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockLocalDataSource = MockModelLocalDataSource();
    mockRemoteDataSource = MockModelRemoteDataSource();
    mockNetworkInfo = MockNetworkInfo();

    repository = ModelRepositoryImpl(
      localDataSource: mockLocalDataSource,
      remoteDataSource: mockRemoteDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  group('getAvailableModels', () {
    test('should return cached models when cache is valid', () async {
      // Arrange
      final cachedModels = [
        AIModelDto(id: '1', name: 'Model 1'),
        AIModelDto(id: '2', name: 'Model 2'),
      ];

      when(() => mockLocalDataSource.getCachedModelCatalog())
          .thenAnswer((_) async => CachedCatalog(
                models: cachedModels,
                fetchedAt: DateTime.now(),
              ));

      // Act
      final result = await repository.getAvailableModels();

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Should return models'),
        (models) => expect(models.length, 2),
      );
      verifyNever(() => mockRemoteDataSource.fetchModelCatalog());
    });

    test('should fetch from remote when online and cache stale', () async {
      // Arrange
      when(() => mockLocalDataSource.getCachedModelCatalog())
          .thenAnswer((_) async => CachedCatalog(
                models: [],
                fetchedAt: DateTime.now().subtract(Duration(days: 2)),
              ));

      when(() => mockNetworkInfo.isConnected)
          .thenAnswer((_) async => true);

      final remoteModels = [
        AIModelDto(id: '1', name: 'Fresh Model'),
      ];

      when(() => mockRemoteDataSource.fetchModelCatalog())
          .thenAnswer((_) async => remoteModels);

      when(() => mockLocalDataSource.cacheModelCatalog(any()))
          .thenAnswer((_) async {});

      // Act
      final result = await repository.getAvailableModels();

      // Assert
      verify(() => mockRemoteDataSource.fetchModelCatalog()).called(1);
      verify(() => mockLocalDataSource.cacheModelCatalog(remoteModels)).called(1);
    });
  });
}
```

## Widget Testing

### Component Tests

```dart
// test/widget/features/model_hub/widgets/model_card_test.dart
void main() {
  group('ModelCard', () {
    late AIModel testModel;

    setUp(() {
      testModel = AIModel(
        id: 'test-id',
        name: 'Test Model 3B',
        description: 'A test model for testing',
        type: ModelType.llm,
        parameterCount: 3,
        fileSizeBytes: 2147483648, // 2GB
        requiredRamMb: 4000,
        status: DownloadStatus.notDownloaded,
      );
    });

    testWidgets('displays model name and description', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModelCard(model: testModel),
          ),
        ),
      );

      expect(find.text('Test Model 3B'), findsOneWidget);
      expect(find.text('A test model for testing'), findsOneWidget);
    });

    testWidgets('displays formatted file size', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModelCard(model: testModel),
          ),
        ),
      );

      expect(find.text('2.0 GB'), findsOneWidget);
    });

    testWidgets('shows download button when not downloaded', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModelCard(
              model: testModel,
              onDownload: () {},
            ),
          ),
        ),
      );

      expect(find.text('Download'), findsOneWidget);
      expect(find.byIcon(Icons.download), findsOneWidget);
    });

    testWidgets('shows progress bar when downloading', (tester) async {
      final downloadingModel = testModel.copyWith(
        status: DownloadStatus.downloading,
        downloadProgress: 0.45,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModelCard(model: downloadingModel),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('45%'), findsOneWidget);
    });

    testWidgets('shows load button when downloaded', (tester) async {
      final downloadedModel = testModel.copyWith(
        status: DownloadStatus.downloaded,
        localPath: '/path/to/model',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModelCard(
              model: downloadedModel,
              onLoad: () {},
            ),
          ),
        ),
      );

      expect(find.text('Load'), findsOneWidget);
    });

    testWidgets('shows warning icon when model exceeds recommended', (tester) async {
      final largeModel = testModel.copyWith(parameterCount: 10);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            deviceProfileProvider.overrideWithValue(
              AsyncValue.data(DeviceProfile(
                maxRecommendedParams: 7,
                tier: DeviceTier.high,
              )),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ModelCard(model: largeModel),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.warning_amber), findsOneWidget);
    });

    testWidgets('calls onDownload when download button tapped', (tester) async {
      bool downloadCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModelCard(
              model: testModel,
              onDownload: () => downloadCalled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Download'));
      await tester.pump();

      expect(downloadCalled, true);
    });
  });
}
```

### Screen Tests

```dart
// test/widget/features/chat/screens/chat_screen_test.dart
void main() {
  group('ChatScreen', () {
    testWidgets('shows empty state when no messages', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatMessagesProvider.overrideWithValue(AsyncValue.data([])),
            activeModelProvider.overrideWithValue(AsyncValue.data(testModel)),
          ],
          child: MaterialApp(home: ChatScreen()),
        ),
      );

      expect(find.text('Start a conversation'), findsOneWidget);
    });

    testWidgets('displays messages in correct order', (tester) async {
      final messages = [
        Message(role: MessageRole.user, content: 'Hello'),
        Message(role: MessageRole.assistant, content: 'Hi there!'),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatMessagesProvider.overrideWithValue(AsyncValue.data(messages)),
            activeModelProvider.overrideWithValue(AsyncValue.data(testModel)),
          ],
          child: MaterialApp(home: ChatScreen()),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Hi there!'), findsOneWidget);
    });

    testWidgets('shows thinking indicator when generating', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatMessagesProvider.overrideWithValue(AsyncValue.data([
              Message(role: MessageRole.user, content: 'Hello'),
            ])),
            isGeneratingProvider.overrideWithValue(true),
            activeModelProvider.overrideWithValue(AsyncValue.data(testModel)),
          ],
          child: MaterialApp(home: ChatScreen()),
        ),
      );

      expect(find.byType(ThinkingIndicator), findsOneWidget);
    });

    testWidgets('sends message when submit pressed', (tester) async {
      final mockController = MockChatController();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatControllerProvider.overrideWith((_) => mockController),
            chatMessagesProvider.overrideWithValue(AsyncValue.data([])),
            activeModelProvider.overrideWithValue(AsyncValue.data(testModel)),
          ],
          child: MaterialApp(home: ChatScreen()),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      verify(() => mockController.sendMessage('Test message')).called(1);
    });

    testWidgets('shows limitations banner', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatMessagesProvider.overrideWithValue(AsyncValue.data([])),
            activeModelProvider.overrideWithValue(AsyncValue.data(testModel)),
          ],
          child: MaterialApp(home: ChatScreen()),
        ),
      );

      expect(find.text('No internet access'), findsOneWidget);
    });
  });
}
```

## Integration Testing

### Model Download Flow

```dart
// test/integration/model_download_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Model Download Flow', () {
    testWidgets('complete download flow', (tester) async {
      await tester.pumpWidget(const PocketPalApp());
      await tester.pumpAndSettle();

      // Navigate to Model Hub
      await tester.tap(find.byIcon(Icons.hub));
      await tester.pumpAndSettle();

      // Find a model card
      expect(find.byType(ModelCard), findsWidgets);

      // Tap download on first model
      await tester.tap(find.text('Download').first);
      await tester.pump();

      // Should show safety dialog for some models
      if (find.text('Before You Download').evaluate().isNotEmpty) {
        await tester.tap(find.text('Download Anyway'));
        await tester.pump();
      }

      // Should show progress
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      // Wait for download (mocked in test)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should show Load button after download
      expect(find.text('Load'), findsOneWidget);
    });
  });
}
```

### Chat Flow

```dart
// test/integration/chat_flow_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Chat Flow', () {
    testWidgets('send message and receive response', (tester) async {
      await tester.pumpWidget(const PocketPalApp());
      await tester.pumpAndSettle();

      // Assume model is loaded, navigate to chat
      await tester.tap(find.byIcon(Icons.chat));
      await tester.pumpAndSettle();

      // Type message
      await tester.enterText(
        find.byType(TextField),
        'What is 2 + 2?',
      );

      // Send message
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      // User message should appear
      expect(find.text('What is 2 + 2?'), findsOneWidget);

      // Thinking indicator should appear
      expect(find.byType(ThinkingIndicator), findsOneWidget);

      // Wait for response (mocked inference)
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Response should appear
      expect(find.byType(ChatBubble), findsNWidgets(2));
    });
  });
}
```

## Test Helpers

### Pump App Helper

```dart
// test/helpers/pump_app.dart
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<Override>? overrides,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    await pumpWidget(
      ProviderScope(
        overrides: overrides ?? [],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          home: widget,
        ),
      ),
    );
  }

  Future<void> pumpAppWithRouter({
    List<Override>? overrides,
    String initialLocation = '/',
  }) async {
    await pumpWidget(
      ProviderScope(
        overrides: overrides ?? [],
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: testRouter(initialLocation: initialLocation),
        ),
      ),
    );
  }
}
```

### Mock Providers

```dart
// test/mocks/mock_providers.dart
final testModel = AIModel(
  id: 'test-model',
  name: 'Test Model',
  type: ModelType.llm,
  parameterCount: 3,
  fileSizeBytes: 2000000000,
  requiredRamMb: 4000,
  status: DownloadStatus.downloaded,
  localPath: '/path/to/model',
);

final testDeviceProfile = DeviceProfile(
  totalRamMb: 8000,
  availableRamMb: 6000,
  tier: DeviceTier.high,
  maxRecommendedParams: 7,
);

List<Override> defaultTestOverrides = [
  deviceProfileProvider.overrideWithValue(
    AsyncValue.data(testDeviceProfile),
  ),
  activeModelProvider.overrideWithValue(
    AsyncValue.data(testModel),
  ),
];
```

## Running Tests

### Commands

```bash
# Run all unit tests
flutter test test/unit/

# Run all widget tests
flutter test test/widget/

# Run integration tests
flutter test integration_test/

# Run with coverage
flutter test --coverage

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html

# Run specific test file
flutter test test/unit/domain/usecases/download_model_usecase_test.dart

# Run tests matching pattern
flutter test --name "should download model"

# Run tests with verbose output
flutter test --reporter expanded
```

### CI/CD Configuration

```yaml
# .github/workflows/test.yml
name: Tests

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.x'
          channel: 'stable'

      - name: Install dependencies
        run: flutter pub get

      - name: Analyze
        run: flutter analyze

      - name: Run unit tests
        run: flutter test test/unit/ --coverage

      - name: Run widget tests
        run: flutter test test/widget/

      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          file: coverage/lcov.info
```

## Coverage Requirements

| Component | Minimum Coverage |
|-----------|------------------|
| Domain Layer (Entities, Use Cases) | 90% |
| Data Layer (Repositories, DTOs) | 80% |
| Core Services | 80% |
| UI Widgets | 70% |
| Overall | 75% |
