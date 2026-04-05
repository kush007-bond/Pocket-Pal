import 'dart:typed_data';

/// Interface for screen capture functionality.
abstract class ScreenCaptureInterface {
  /// Check if screen capture permission is granted.
  Future<bool> hasPermission();

  /// Request screen capture permission.
  Future<bool> requestPermission();

  /// Capture the current screen.
  Future<Uint8List?> captureScreen();

  /// Start continuous screen capture.
  Stream<Uint8List> startContinuousCapture({
    Duration interval = const Duration(seconds: 1),
  });

  /// Stop continuous capture.
  void stopContinuousCapture();

  /// Dispose resources.
  void dispose();
}
