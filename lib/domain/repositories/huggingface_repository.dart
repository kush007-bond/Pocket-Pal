import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';

/// Repository interface for HuggingFace operations.
abstract class HuggingFaceRepository {
  /// Search models with optional filters.
  ///
  /// [query] - Search query string
  /// [task] - Filter by task type
  /// [sort] - Sort order (default: trending)
  /// [limit] - Max number of results
  Future<List<HuggingFaceModel>> searchModels({
    String? query,
    HFModelTask? task,
    HFSortOrder sort = HFSortOrder.trending,
    int limit = 20,
  });

  /// Get detailed model information.
  Future<HuggingFaceModel> getModelDetails(String modelId);

  /// Get available GGUF files for a model.
  Future<List<HuggingFaceModelFile>> getModelFiles(String modelId);

  /// Download a model file.
  ///
  /// Returns a stream of download progress (0.0 to 1.0).
  Stream<double> downloadModel({
    required String modelId,
    required String filename,
    required String savePath,
  });

  /// Cancel an ongoing download.
  void cancelDownload(String modelId);
}
