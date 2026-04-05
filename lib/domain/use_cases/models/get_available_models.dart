import 'package:pocket_pal/domain/entities/ai_model.dart';
import 'package:pocket_pal/domain/repositories/model_repository.dart';

/// Use case for getting available AI models.
class GetAvailableModelsUseCase {
  const GetAvailableModelsUseCase(this._repository);

  final ModelRepository _repository;

  /// Execute the use case.
  Future<List<AIModel>> call() async {
    return _repository.getAvailableModels();
  }

  /// Get only downloaded models.
  Future<List<AIModel>> getDownloaded() async {
    return _repository.getDownloadedModels();
  }

  /// Search for models by query.
  Future<List<AIModel>> search(String query) async {
    return _repository.searchModels(query);
  }
}
