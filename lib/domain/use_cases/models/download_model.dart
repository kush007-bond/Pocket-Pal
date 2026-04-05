import 'package:pocket_pal/domain/entities/ai_model.dart';
import 'package:pocket_pal/domain/repositories/model_repository.dart';

/// Use case for downloading an AI model.
class DownloadModelUseCase {
  const DownloadModelUseCase(this._repository);

  final ModelRepository _repository;

  /// Execute the use case.
  ///
  /// Returns a stream of download progress (0.0 to 1.0).
  Stream<double> call(AIModel model) {
    return _repository.downloadModel(model);
  }
}
