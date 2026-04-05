# Vision Agent Skill

<skill>
name: vision-agent
description: Screen capture, vision model integration, and contextual AI assistance based on screen content
version: 1.0.0
author: Pocket Pal Team
tags: [vision, screen-capture, ocr, accessibility, overlay, multimodal]
</skill>

## Overview

The Vision Agent provides contextual AI assistance by analyzing the user's current screen. This skill covers:
- Screen capture permission handling
- Image preprocessing for vision models
- Vision model inference integration
- Floating overlay UI
- Context-aware response generation
- Privacy-preserving local processing

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     Vision Agent Architecture                    │
└─────────────────────────────────────────────────────────────────┘

                    User Interaction
                          │
                          ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Floating Overlay UI                          │
│  ┌─────────────┐  ┌─────────────────────┐  ┌─────────────────┐ │
│  │   FAB       │  │  Quick Query Input  │  │  Response Card  │ │
│  │   Button    │  │  with suggestions   │  │  with context   │ │
│  └─────────────┘  └─────────────────────┘  └─────────────────┘ │
└───────────────────────────────┬─────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Vision Controller                            │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐ │
│  │ Permission      │  │ Capture         │  │ Query           │ │
│  │ Manager         │  │ Orchestrator    │  │ Processor       │ │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘ │
└───────────────────────────────┬─────────────────────────────────┘
                                │
           ┌────────────────────┼────────────────────┐
           ▼                    ▼                    ▼
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────────┐
│ Screen Capture  │  │ Image           │  │ Vision Model        │
│ Service         │  │ Preprocessor    │  │ Inference           │
│ (Platform)      │  │                 │  │                     │
└─────────────────┘  └─────────────────┘  └─────────────────────┘
        │                    │                       │
        │                    │                       │
        ▼                    ▼                       ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Platform Layer                               │
│  Android: MediaProjection API    │    iOS: ReplayKit            │
└─────────────────────────────────────────────────────────────────┘
```

## Screen Capture

### Permission Flow

```dart
class ScreenCapturePermissionManager {
  static const _channel = MethodChannel('com.pocketpal/screen_capture');

  Future<PermissionStatus> checkPermission() async {
    final result = await _channel.invokeMethod<int>('checkPermission');
    return PermissionStatus.values[result ?? 0];
  }

  Future<bool> requestPermission() async {
    // Show explanation dialog first
    final shouldProceed = await _showExplanationDialog();
    if (!shouldProceed) return false;

    final granted = await _channel.invokeMethod<bool>('requestPermission');
    return granted ?? false;
  }

  Future<bool> _showExplanationDialog() async {
    return await showDialog<bool>(
      context: navigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        title: Text('Screen Access Required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'To help you with what\'s on your screen, Pocket Pal needs permission to capture your display.',
            ),
            SizedBox(height: Spacing.md),
            _PrivacyAssurance(
              icon: Icons.lock,
              text: 'Screen captures are processed locally on your device',
            ),
            _PrivacyAssurance(
              icon: Icons.cloud_off,
              text: 'No images are sent to any server',
            ),
            _PrivacyAssurance(
              icon: Icons.delete_outline,
              text: 'Captures are deleted immediately after analysis',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Allow'),
          ),
        ],
      ),
    ) ?? false;
  }
}
```

### Android Implementation

```kotlin
// android/app/src/main/kotlin/.../ScreenCaptureService.kt
class ScreenCaptureService : Service() {
    private var mediaProjection: MediaProjection? = null
    private var virtualDisplay: VirtualDisplay? = null
    private var imageReader: ImageReader? = null

    fun captureScreen(): Bitmap? {
        val image = imageReader?.acquireLatestImage() ?: return null

        try {
            val planes = image.planes
            val buffer = planes[0].buffer
            val pixelStride = planes[0].pixelStride
            val rowStride = planes[0].rowStride
            val rowPadding = rowStride - pixelStride * image.width

            val bitmap = Bitmap.createBitmap(
                image.width + rowPadding / pixelStride,
                image.height,
                Bitmap.Config.ARGB_8888
            )
            bitmap.copyPixelsFromBuffer(buffer)

            return Bitmap.createBitmap(bitmap, 0, 0, image.width, image.height)
        } finally {
            image.close()
        }
    }

    fun startCapture(resultCode: Int, data: Intent) {
        val mediaProjectionManager = getSystemService(Context.MEDIA_PROJECTION_SERVICE)
            as MediaProjectionManager
        mediaProjection = mediaProjectionManager.getMediaProjection(resultCode, data)

        val metrics = resources.displayMetrics
        imageReader = ImageReader.newInstance(
            metrics.widthPixels,
            metrics.heightPixels,
            PixelFormat.RGBA_8888,
            2
        )

        virtualDisplay = mediaProjection?.createVirtualDisplay(
            "ScreenCapture",
            metrics.widthPixels,
            metrics.heightPixels,
            metrics.densityDpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader?.surface,
            null,
            null
        )
    }

    fun stopCapture() {
        virtualDisplay?.release()
        mediaProjection?.stop()
        imageReader?.close()
    }
}
```

### iOS Implementation

```swift
// ios/Runner/ScreenCaptureManager.swift
import ReplayKit

class ScreenCaptureManager: NSObject {
    private let recorder = RPScreenRecorder.shared()
    private var captureCompletion: ((UIImage?) -> Void)?

    func captureScreen(completion: @escaping (UIImage?) -> Void) {
        guard recorder.isAvailable else {
            completion(nil)
            return
        }

        // Use the sample buffer approach for single frame capture
        recorder.startCapture { [weak self] sampleBuffer, bufferType, error in
            guard bufferType == .video, error == nil else { return }

            if let image = self?.imageFromSampleBuffer(sampleBuffer) {
                DispatchQueue.main.async {
                    self?.recorder.stopCapture { _ in }
                    completion(image)
                }
            }
        }
    }

    private func imageFromSampleBuffer(_ sampleBuffer: CMSampleBuffer) -> UIImage? {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return nil
        }

        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        let context = CIContext()

        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else {
            return nil
        }

        return UIImage(cgImage: cgImage)
    }
}
```

## Image Preprocessing

### Preparing Images for Vision Models

```dart
class VisionImagePreprocessor {
  /// Resize and normalize image for vision model input
  Future<Uint8List> preprocess(
    Uint8List imageBytes, {
    required int targetWidth,
    required int targetHeight,
  }) async {
    // Decode image
    final image = img.decodeImage(imageBytes);
    if (image == null) throw ImageProcessingException('Failed to decode image');

    // Calculate aspect-preserving resize
    final aspectRatio = image.width / image.height;
    int newWidth, newHeight;

    if (aspectRatio > 1) {
      newWidth = targetWidth;
      newHeight = (targetWidth / aspectRatio).round();
    } else {
      newHeight = targetHeight;
      newWidth = (targetHeight * aspectRatio).round();
    }

    // Resize with high-quality interpolation
    final resized = img.copyResize(
      image,
      width: newWidth,
      height: newHeight,
      interpolation: img.Interpolation.cubic,
    );

    // Pad to target size (center the image)
    final padded = img.Image(width: targetWidth, height: targetHeight);
    final xOffset = (targetWidth - newWidth) ~/ 2;
    final yOffset = (targetHeight - newHeight) ~/ 2;

    img.compositeImage(padded, resized, dstX: xOffset, dstY: yOffset);

    return img.encodePng(padded);
  }

  /// Extract text regions for focused analysis
  Future<List<TextRegion>> detectTextRegions(Uint8List imageBytes) async {
    // Use platform OCR or lightweight text detection model
    // This helps the vision model focus on text-heavy areas
    return await _platformOcr.detectRegions(imageBytes);
  }
}
```

## Vision Query Processing

### Query Types

```dart
enum VisionQueryType {
  /// "What's on this screen?"
  generalDescription,

  /// "What does this error mean?"
  errorExplanation,

  /// "Help me fill out this form"
  formAssistance,

  /// "Read the text on screen"
  textExtraction,

  /// "Summarize this page"
  contentSummary,

  /// "What app is this?"
  appIdentification,

  /// Custom user query
  custom,
}
```

### Context Builder

```dart
class VisionContextBuilder {
  String buildPrompt({
    required VisionQueryType queryType,
    required String? userQuery,
    required String? detectedAppName,
    required List<TextRegion>? textRegions,
  }) {
    final buffer = StringBuffer();

    // System context
    buffer.writeln('You are a helpful AI assistant analyzing a mobile screen.');
    buffer.writeln('Provide concise, actionable responses.');
    buffer.writeln();

    // App context if available
    if (detectedAppName != null) {
      buffer.writeln('The user is currently using: $detectedAppName');
    }

    // OCR context if available
    if (textRegions != null && textRegions.isNotEmpty) {
      buffer.writeln('Detected text on screen:');
      for (final region in textRegions.take(10)) {
        buffer.writeln('- ${region.text}');
      }
      buffer.writeln();
    }

    // Query-specific instructions
    buffer.writeln(_getQueryInstructions(queryType));
    buffer.writeln();

    // User's actual question
    if (userQuery != null && userQuery.isNotEmpty) {
      buffer.writeln('User question: $userQuery');
    }

    return buffer.toString();
  }

  String _getQueryInstructions(VisionQueryType type) {
    return switch (type) {
      VisionQueryType.generalDescription =>
        'Describe what you see on this screen. Focus on the main content and any important UI elements.',

      VisionQueryType.errorExplanation =>
        'Identify any error messages or warnings. Explain what they mean and suggest how to fix them.',

      VisionQueryType.formAssistance =>
        'Identify form fields visible on screen. Help the user understand what information is needed.',

      VisionQueryType.textExtraction =>
        'Extract and list all readable text from the screen.',

      VisionQueryType.contentSummary =>
        'Provide a brief summary of the content shown on screen.',

      VisionQueryType.appIdentification =>
        'Identify the app being used and describe its current state.',

      VisionQueryType.custom =>
        'Answer the user\'s question based on what you can see on the screen.',
    };
  }
}
```

## Floating Overlay UI

### Overlay Service

```dart
class VisionOverlayService {
  OverlayEntry? _fabEntry;
  OverlayEntry? _panelEntry;

  final _stateController = BehaviorSubject<VisionOverlayState>.seeded(
    VisionOverlayState.collapsed,
  );

  Stream<VisionOverlayState> get stateStream => _stateController.stream;

  void showFab(BuildContext context) {
    _fabEntry = OverlayEntry(
      builder: (context) => Positioned(
        right: 16,
        bottom: 100,
        child: VisionFab(
          onTap: () => expandPanel(context),
          onLongPress: () => showQuickActions(context),
        ),
      ),
    );

    Overlay.of(context).insert(_fabEntry!);
  }

  void expandPanel(BuildContext context) {
    _stateController.add(VisionOverlayState.expanded);

    _panelEntry = OverlayEntry(
      builder: (context) => VisionQueryPanel(
        onCapture: _handleCapture,
        onClose: collapsePanel,
        onQuerySubmit: _handleQuery,
      ),
    );

    Overlay.of(context).insert(_panelEntry!);
  }

  void collapsePanel() {
    _panelEntry?.remove();
    _panelEntry = null;
    _stateController.add(VisionOverlayState.collapsed);
  }

  Future<void> _handleCapture() async {
    _stateController.add(VisionOverlayState.capturing);

    try {
      final capture = await ref.read(screenCaptureServiceProvider).capture();
      _stateController.add(VisionOverlayState.captured(capture));
    } catch (e) {
      _stateController.add(VisionOverlayState.error(e.toString()));
    }
  }

  Future<void> _handleQuery(String query, Uint8List screenCapture) async {
    _stateController.add(VisionOverlayState.analyzing);

    try {
      final response = await ref.read(visionAnalyzerProvider).analyze(
        image: screenCapture,
        query: query,
      );

      _stateController.add(VisionOverlayState.result(response));
    } catch (e) {
      _stateController.add(VisionOverlayState.error(e.toString()));
    }
  }
}
```

### FAB Widget

```dart
class VisionFab extends StatefulWidget {
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  State<VisionFab> createState() => _VisionFabState();
}

class _VisionFabState extends State<VisionFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(
                    0.3 + (_pulseController.value * 0.2),
                  ),
                  blurRadius: 12 + (_pulseController.value * 8),
                  spreadRadius: 2 + (_pulseController.value * 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.visibility,
              color: Colors.white,
              size: 28,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
}
```

## Quick Suggestions

```dart
class VisionQuickSuggestions extends StatelessWidget {
  final Function(String) onSuggestionTap;

  static const suggestions = [
    QuickSuggestion(
      icon: Icons.help_outline,
      text: 'What\'s on this screen?',
      queryType: VisionQueryType.generalDescription,
    ),
    QuickSuggestion(
      icon: Icons.error_outline,
      text: 'Explain this error',
      queryType: VisionQueryType.errorExplanation,
    ),
    QuickSuggestion(
      icon: Icons.text_fields,
      text: 'Read the text',
      queryType: VisionQueryType.textExtraction,
    ),
    QuickSuggestion(
      icon: Icons.summarize,
      text: 'Summarize this',
      queryType: VisionQueryType.contentSummary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: suggestions.map((s) => ActionChip(
        avatar: Icon(s.icon, size: 18),
        label: Text(s.text),
        onPressed: () => onSuggestionTap(s.text),
      )).toList(),
    );
  }
}
```

## Privacy Considerations

### Data Handling Rules

1. **Never store screenshots** - Process in memory only
2. **Clear buffers immediately** after analysis
3. **No cloud transmission** - All processing is local
4. **User control** - Easy way to disable/enable
5. **Visible indicator** when capture is active
6. **Exclude sensitive apps** - Banking, password managers

### Sensitive App Detection

```dart
class SensitiveAppDetector {
  static const sensitivePackages = [
    // Banking apps
    'com.chase.sig.android',
    'com.wf.wellsfargomobile',
    'com.bankofamerica.cashpromobile',

    // Password managers
    'com.lastpass.lpandroid',
    'com.onepassword.android',
    'com.bitwarden.android',

    // Authentication apps
    'com.google.android.apps.authenticator2',
    'com.authy.authy',
  ];

  Future<bool> isCurrentAppSensitive() async {
    final currentPackage = await _getCurrentForegroundPackage();
    return sensitivePackages.contains(currentPackage);
  }

  Future<void> checkBeforeCapture() async {
    if (await isCurrentAppSensitive()) {
      throw SensitiveAppException(
        'Screen capture is disabled for security apps. '
        'Please switch to a different app.',
      );
    }
  }
}
```

## Testing

### Unit Tests

```dart
group('VisionContextBuilder', () {
  test('builds correct prompt for error explanation', () {
    final builder = VisionContextBuilder();
    final prompt = builder.buildPrompt(
      queryType: VisionQueryType.errorExplanation,
      userQuery: null,
      detectedAppName: 'Settings',
      textRegions: [TextRegion(text: 'Error: Network unavailable')],
    );

    expect(prompt, contains('error'));
    expect(prompt, contains('Settings'));
    expect(prompt, contains('Network unavailable'));
  });
});
```

### Integration Tests

```dart
testWidgets('Vision FAB expands to query panel on tap', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: VisionOverlayWidget(),
        ),
      ),
    ),
  );

  // Find and tap FAB
  await tester.tap(find.byType(VisionFab));
  await tester.pumpAndSettle();

  // Query panel should be visible
  expect(find.byType(VisionQueryPanel), findsOneWidget);
  expect(find.text('What\'s on this screen?'), findsOneWidget);
});
```
