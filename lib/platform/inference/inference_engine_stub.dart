import 'package:pocket_pal/platform/inference/inference_engine_interface.dart';

/// Stub implementation of InferenceEngineInterface.
/// Replace with actual llama.cpp/ONNX bindings.
class InferenceEngineStub implements InferenceEngineInterface {
  bool _isLoaded = false;

  @override
  Future<void> initialize() async {
    // TODO: Initialize native FFI bindings
  }

  @override
  Future<bool> loadModel(String modelPath) async {
    // TODO: Load model via FFI
    _isLoaded = true;
    return true;
  }

  @override
  Future<void> unloadModel() async {
    // TODO: Unload model via FFI
    _isLoaded = false;
  }

  @override
  bool get isModelLoaded => _isLoaded;

  @override
  Stream<String> generateCompletion({
    required String prompt,
    int maxTokens = 512,
    double temperature = 0.7,
    double topP = 0.9,
    List<String>? stopSequences,
  }) async* {
    // TODO: Implement via FFI
    yield 'Inference engine not connected. ';
    yield 'This is a placeholder response.';
  }

  @override
  Future<int> tokenCount(String text) async {
    // TODO: Implement via FFI
    return text.split(' ').length;
  }

  @override
  Future<void> dispose() async {
    await unloadModel();
  }
}
