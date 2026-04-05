import 'package:pocket_pal/domain/entities/ai_model.dart';

/// Callback for model loading progress.
typedef ModelLoadProgressCallback = void Function(double progress);

/// Use case for loading a model into memory for inference.
///
/// This is a stub that will be connected to the platform inference engine.
class LoadModelUseCase {
  const LoadModelUseCase();

  /// Execute the use case.
  ///
  /// Loads the model into memory for inference.
  /// [onProgress] is called with progress updates (0.0 to 1.0).
  Future<void> call(
    AIModel model, {
    ModelLoadProgressCallback? onProgress,
  }) async {
    // TODO: Implement via InferenceEngine
    // This will call the platform layer to load the model
    throw UnimplementedError('LoadModelUseCase not yet implemented');
  }

  /// Unload the currently loaded model from memory.
  Future<void> unload() async {
    // TODO: Implement via InferenceEngine
    throw UnimplementedError('unload not yet implemented');
  }

  /// Check if a model is currently loaded.
  bool isLoaded(String modelId) {
    // TODO: Implement via InferenceEngine
    return false;
  }
}
