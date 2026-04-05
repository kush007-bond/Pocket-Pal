import 'package:path_provider/path_provider.dart';

import 'package:pocket_pal/core/utils/logger.dart';
import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/repositories/huggingface_repository.dart';

/// Use case for downloading a HuggingFace model.
class DownloadHFModelUseCase {
  const DownloadHFModelUseCase(this._repository);

  final HuggingFaceRepository _repository;

  /// Execute the download.
  ///
  /// Downloads the specified file and returns a progress stream (0.0 to 1.0).
  Stream<double> call({
    required HuggingFaceModel model,
    required HuggingFaceModelFile file,
  }) async* {
    // Get download directory
    final dir = await getApplicationDocumentsDirectory();
    final savePath = '${dir.path}/models/${file.filename}';

    AppLogger.i('Starting HF model download: ${file.filename} -> $savePath');

    yield* _repository.downloadModel(
      modelId: model.modelId,
      filename: file.filename,
      savePath: savePath,
    );
  }

  /// Get the save path for a file.
  Future<String> getSavePath(HuggingFaceModelFile file) async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/models/${file.filename}';
  }

  /// Cancel an ongoing download.
  void cancel(String modelId) {
    _repository.cancelDownload(modelId);
  }
}
