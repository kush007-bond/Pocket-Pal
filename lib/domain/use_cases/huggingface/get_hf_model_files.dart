import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/repositories/huggingface_repository.dart';

/// Use case for getting GGUF files from a HuggingFace model.
class GetHFModelFilesUseCase {
  const GetHFModelFilesUseCase(this._repository);

  final HuggingFaceRepository _repository;

  /// Execute the use case.
  ///
  /// Returns a list of available GGUF files for the model.
  Future<List<HuggingFaceModelFile>> call(String modelId) {
    return _repository.getModelFiles(modelId);
  }
}
