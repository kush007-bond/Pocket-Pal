import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';
import 'package:pocket_pal/domain/repositories/huggingface_repository.dart';

/// Use case for searching HuggingFace models.
class SearchHFModelsUseCase {
  const SearchHFModelsUseCase(this._repository);

  final HuggingFaceRepository _repository;

  /// Execute the search.
  ///
  /// Returns a list of models matching the query and filters.
  Future<List<HuggingFaceModel>> call({
    String? query,
    HFModelTask? task,
    HFSortOrder sort = HFSortOrder.trending,
    int limit = 20,
  }) {
    return _repository.searchModels(
      query: query,
      task: task,
      sort: sort,
      limit: limit,
    );
  }
}
