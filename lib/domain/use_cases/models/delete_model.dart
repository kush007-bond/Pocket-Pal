import 'package:pocket_pal/domain/repositories/model_repository.dart';

/// Use case for deleting a downloaded AI model.
class DeleteModelUseCase {
  const DeleteModelUseCase(this._repository);

  final ModelRepository _repository;

  /// Execute the use case.
  Future<void> call(String modelId) async {
    await _repository.deleteModel(modelId);
  }
}
