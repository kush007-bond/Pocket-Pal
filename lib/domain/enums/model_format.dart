/// Model format enumeration.
///
/// Supported model file formats.
enum ModelFormat {
  /// GGUF format for llama.cpp
  gguf,

  /// ONNX format for cross-platform inference
  onnx,

  /// TensorFlow Lite format
  tflite,

  /// CoreML format for iOS
  coreml,
}

/// Extension methods for [ModelFormat].
extension ModelFormatExtension on ModelFormat {
  /// Display name for the format.
  String get displayName {
    switch (this) {
      case ModelFormat.gguf:
        return 'GGUF';
      case ModelFormat.onnx:
        return 'ONNX';
      case ModelFormat.tflite:
        return 'TFLite';
      case ModelFormat.coreml:
        return 'CoreML';
    }
  }

  /// File extension for the format.
  String get fileExtension {
    switch (this) {
      case ModelFormat.gguf:
        return '.gguf';
      case ModelFormat.onnx:
        return '.onnx';
      case ModelFormat.tflite:
        return '.tflite';
      case ModelFormat.coreml:
        return '.mlmodel';
    }
  }

  /// Runtime name for the format.
  String get runtimeName {
    switch (this) {
      case ModelFormat.gguf:
        return 'llama.cpp';
      case ModelFormat.onnx:
        return 'ONNX Runtime';
      case ModelFormat.tflite:
        return 'TensorFlow Lite';
      case ModelFormat.coreml:
        return 'Core ML';
    }
  }
}
