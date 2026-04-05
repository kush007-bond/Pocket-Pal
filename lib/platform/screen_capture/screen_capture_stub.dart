import 'dart:async';
import 'dart:typed_data';

import 'package:pocket_pal/platform/screen_capture/screen_capture_interface.dart';

/// Stub implementation of ScreenCaptureInterface.
class ScreenCaptureStub implements ScreenCaptureInterface {
  StreamController<Uint8List>? _captureController;
  Timer? _captureTimer;

  @override
  Future<bool> hasPermission() async {
    // TODO: Check via platform channel
    return false;
  }

  @override
  Future<bool> requestPermission() async {
    // TODO: Request via platform channel
    return false;
  }

  @override
  Future<Uint8List?> captureScreen() async {
    // TODO: Capture via platform channel
    return null;
  }

  @override
  Stream<Uint8List> startContinuousCapture({
    Duration interval = const Duration(seconds: 1),
  }) {
    _captureController = StreamController<Uint8List>();
    // TODO: Implement actual capture
    return _captureController!.stream;
  }

  @override
  void stopContinuousCapture() {
    _captureTimer?.cancel();
    _captureController?.close();
  }

  @override
  void dispose() {
    stopContinuousCapture();
  }
}
