/// Interface for native inference engine bridge.
abstract class InferenceEngineInterface {
  /// Initialize the inference engine.
  Future<void> initialize();

  /// Load a model from path.
  Future<bool> loadModel(String modelPath);

  /// Unload the current model.
  Future<void> unloadModel();

  /// Check if a model is loaded.
  bool get isModelLoaded;

  /// Generate a completion for the given prompt.
  Stream<String> generateCompletion({
    required String prompt,
    int maxTokens = 512,
    double temperature = 0.7,
    double topP = 0.9,
    List<String>? stopSequences,
  });

  /// Get the number of tokens in a text.
  Future<int> tokenCount(String text);

  /// Dispose resources.
  Future<void> dispose();
}
