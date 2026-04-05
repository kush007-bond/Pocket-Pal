import 'package:pocket_pal/domain/entities/screen_capture.dart';
import 'package:uuid/uuid.dart';

/// Use case for capturing the screen.
///
/// This is a stub that will be connected to the platform screen capture service.
class CaptureScreenUseCase {
  const CaptureScreenUseCase();

  /// Execute the use case.
  ///
  /// Captures the current screen and returns a ScreenCapture entity.
  Future<ScreenCapture> call() async {
    // TODO: Implement via platform screen capture service
    // This will call the platform layer to capture the screen

    // For now, return a placeholder
    return ScreenCapture(id: const Uuid().v4(), capturedAt: DateTime.now());
  }

  /// Request screen capture permission.
  Future<bool> requestPermission() async {
    // TODO: Implement via platform screen capture service
    throw UnimplementedError('requestPermission not yet implemented');
  }

  /// Check if screen capture permission is granted.
  Future<bool> hasPermission() async {
    // TODO: Implement via platform screen capture service
    return false;
  }
}
