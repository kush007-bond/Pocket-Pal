import 'dart:typed_data';

import 'package:pocket_pal/domain/entities/screen_capture.dart';

/// Use case for analyzing an image using vision models.
///
/// This is a stub that will be connected to the platform inference engine.
class AnalyzeImageUseCase {
  const AnalyzeImageUseCase();

  /// Execute the use case with raw image data.
  ///
  /// [imageData] - Raw image bytes
  /// [query] - Optional query about the image
  Future<String> call(Uint8List imageData, {String? query}) async {
    // TODO: Implement via InferenceEngine
    throw UnimplementedError('AnalyzeImageUseCase not yet implemented');
  }

  /// Analyze a screen capture.
  Future<ScreenCapture> analyzeCapture(
    ScreenCapture capture, {
    bool extractText = true,
    bool describeScene = true,
  }) async {
    // TODO: Implement via InferenceEngine
    // This will run OCR and/or scene description
    throw UnimplementedError('analyzeCapture not yet implemented');
  }

  /// Extract text from an image (OCR).
  Future<String> extractText(Uint8List imageData) async {
    // TODO: Implement via InferenceEngine
    throw UnimplementedError('extractText not yet implemented');
  }
}
