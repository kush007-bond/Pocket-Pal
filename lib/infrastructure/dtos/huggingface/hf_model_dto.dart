import 'package:json_annotation/json_annotation.dart';

part 'hf_model_dto.g.dart';

/// Data Transfer Object for HuggingFace model API response.
@JsonSerializable()
class HFModelDto {
  const HFModelDto({
    required this.modelId,
    this.author,
    this.description,
    this.downloads = 0,
    this.likes = 0,
    this.tags = const [],
    this.pipelineTag,
    this.lastModified,
    this.siblings = const [],
    this.cardData,
  });

  /// The full model ID (e.g., "TheBloke/Llama-2-7B-GGUF").
  @JsonKey(name: 'modelId')
  final String modelId;

  /// The author/organization name.
  final String? author;

  /// Model description from model card.
  final String? description;

  /// Total download count.
  final int downloads;

  /// Total like count.
  final int likes;

  /// Model tags (e.g., ["gguf", "llama", "text-generation"]).
  final List<String> tags;

  /// Pipeline task (e.g., "text-generation", "image-to-text").
  @JsonKey(name: 'pipeline_tag')
  final String? pipelineTag;

  /// Last modification date.
  @JsonKey(name: 'lastModified')
  final DateTime? lastModified;

  /// Files in the repository.
  final List<HFSiblingDto> siblings;

  /// Model card data (may contain more description).
  final Map<String, dynamic>? cardData;

  /// Get model name (without author prefix).
  String get name {
    final parts = modelId.split('/');
    return parts.length > 1 ? parts[1] : modelId;
  }

  /// Get author from modelId if not provided.
  String get authorName {
    if (author != null) return author!;
    final parts = modelId.split('/');
    return parts.isNotEmpty ? parts[0] : 'Unknown';
  }

  /// Check if model has GGUF files.
  bool get hasGGUF => siblings.any((s) => s.rfilename.endsWith('.gguf'));

  /// Get only GGUF files.
  List<HFSiblingDto> get ggufFiles =>
      siblings.where((s) => s.rfilename.endsWith('.gguf')).toList();

  factory HFModelDto.fromJson(Map<String, dynamic> json) =>
      _$HFModelDtoFromJson(json);

  Map<String, dynamic> toJson() => _$HFModelDtoToJson(this);
}

/// DTO for sibling files in a HuggingFace repository.
@JsonSerializable()
class HFSiblingDto {
  const HFSiblingDto({
    required this.rfilename,
    this.size,
    this.blobId,
    this.lfs,
  });

  /// Relative filename in the repository.
  final String rfilename;

  /// File size in bytes (may be null, need to fetch from tree API).
  final int? size;

  /// Blob ID for the file.
  final String? blobId;

  /// LFS info if file is stored in LFS.
  final HFLfsDto? lfs;

  /// Get actual file size (from LFS if available).
  int? get actualSize => lfs?.size ?? size;

  factory HFSiblingDto.fromJson(Map<String, dynamic> json) =>
      _$HFSiblingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$HFSiblingDtoToJson(this);
}

/// DTO for LFS file info.
@JsonSerializable()
class HFLfsDto {
  const HFLfsDto({this.size, this.sha256, this.pointerSize});

  /// File size in bytes.
  final int? size;

  /// SHA256 hash of the file.
  final String? sha256;

  /// Pointer file size.
  final int? pointerSize;

  factory HFLfsDto.fromJson(Map<String, dynamic> json) =>
      _$HFLfsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$HFLfsDtoToJson(this);
}
