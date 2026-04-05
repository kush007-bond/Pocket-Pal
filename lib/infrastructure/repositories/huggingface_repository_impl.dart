import 'package:dio/dio.dart';

import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';
import 'package:pocket_pal/domain/repositories/huggingface_repository.dart';
import 'package:pocket_pal/infrastructure/data_sources/remote/huggingface_remote_data_source.dart';
import 'package:pocket_pal/infrastructure/dtos/huggingface/hf_model_dto.dart';
import 'package:pocket_pal/infrastructure/dtos/huggingface/hf_model_file_dto.dart';

/// Implementation of HuggingFaceRepository.
class HuggingFaceRepositoryImpl implements HuggingFaceRepository {
  HuggingFaceRepositoryImpl({
    required HuggingFaceRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final HuggingFaceRemoteDataSource _remoteDataSource;
  final Map<String, CancelToken> _cancelTokens = {};

  @override
  Future<List<HuggingFaceModel>> searchModels({
    String? query,
    HFModelTask? task,
    HFSortOrder sort = HFSortOrder.trending,
    int limit = 20,
  }) async {
    final dtos = await _remoteDataSource.searchModels(
      query: query,
      task: task?.apiValue,
      sort: sort.apiValue,
      limit: limit,
    );

    return dtos.map(_mapDtoToModel).toList();
  }

  @override
  Future<HuggingFaceModel> getModelDetails(String modelId) async {
    final dto = await _remoteDataSource.getModelDetails(modelId);
    final files = await _remoteDataSource.getModelFiles(modelId);

    return _mapDtoToModel(
      dto,
    ).copyWith(ggufFiles: files.map(_mapFileDtoToFile).toList());
  }

  @override
  Future<List<HuggingFaceModelFile>> getModelFiles(String modelId) async {
    final dtos = await _remoteDataSource.getModelFiles(modelId);
    return dtos
        .map((dto) => _mapFileDtoToFileWithModelId(dto, modelId))
        .toList();
  }

  @override
  Stream<double> downloadModel({
    required String modelId,
    required String filename,
    required String savePath,
  }) {
    // Create cancel token for this download
    final cancelToken = CancelToken();
    _cancelTokens[modelId] = cancelToken;

    return _remoteDataSource.downloadFile(
      modelId: modelId,
      filename: filename,
      savePath: savePath,
      cancelToken: cancelToken,
    );
  }

  @override
  void cancelDownload(String modelId) {
    final token = _cancelTokens.remove(modelId);
    token?.cancel('Download cancelled by user');
  }

  /// Map DTO to domain entity.
  HuggingFaceModel _mapDtoToModel(HFModelDto dto) {
    return HuggingFaceModel(
      modelId: dto.modelId,
      author: dto.authorName,
      name: dto.name,
      description: dto.description,
      downloads: dto.downloads,
      likes: dto.likes,
      tags: dto.tags,
      task: HFModelTask.fromApiValue(dto.pipelineTag),
      lastModified: dto.lastModified,
      ggufFiles: dto.ggufFiles
          .map(
            (sibling) => HuggingFaceModelFile(
              filename: sibling.rfilename,
              sizeBytes: sibling.actualSize ?? 0,
              downloadUrl:
                  'https://huggingface.co/${dto.modelId}/resolve/main/${sibling.rfilename}',
              quantization: _parseQuantization(sibling.rfilename),
            ),
          )
          .toList(),
    );
  }

  /// Map file DTO to domain entity.
  HuggingFaceModelFile _mapFileDtoToFile(HFModelFileDto dto) {
    return HuggingFaceModelFile(
      filename: dto.filename,
      sizeBytes: dto.actualSize,
      downloadUrl: '', // Will be set with model ID
      quantization: dto.quantization,
    );
  }

  /// Map file DTO to domain entity with model ID for download URL.
  HuggingFaceModelFile _mapFileDtoToFileWithModelId(
    HFModelFileDto dto,
    String modelId,
  ) {
    return HuggingFaceModelFile(
      filename: dto.filename,
      sizeBytes: dto.actualSize,
      downloadUrl: dto.getDownloadUrl(modelId),
      quantization: dto.quantization,
    );
  }

  /// Parse quantization from filename.
  String? _parseQuantization(String filename) {
    final regex = RegExp(
      r'[.\-_](Q\d+_[KS]_?[MLSK]?)[.\-_]?',
      caseSensitive: false,
    );
    final match = regex.firstMatch(filename);
    return match?.group(1)?.toUpperCase();
  }
}
