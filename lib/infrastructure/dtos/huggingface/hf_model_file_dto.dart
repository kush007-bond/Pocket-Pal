import 'package:json_annotation/json_annotation.dart';

part 'hf_model_file_dto.g.dart';

/// Data Transfer Object for HuggingFace GGUF file from tree API.
@JsonSerializable()
class HFModelFileDto {
  const HFModelFileDto({
    required this.path,
    required this.type,
    this.size,
    this.oid,
    this.lfs,
  });

  /// File path/name in the repository.
  final String path;

  /// Type: "file" or "directory".
  final String type;

  /// File size in bytes.
  final int? size;

  /// Object ID.
  final String? oid;

  /// LFS info if file is stored in LFS.
  final HFFileLfsDto? lfs;

  /// Get filename from path.
  String get filename {
    final parts = path.split('/');
    return parts.last;
  }

  /// Check if this is a GGUF file.
  bool get isGGUF => path.endsWith('.gguf');

  /// Get actual file size (from LFS if available).
  int get actualSize => lfs?.size ?? size ?? 0;

  /// Extract quantization from filename.
  /// Pattern: model-name.Q4_K_M.gguf -> Q4_K_M
  String? get quantization {
    final regex = RegExp(
      r'[.\-_](Q\d+_[KS]_?[MLSK]?)[.\-_]?',
      caseSensitive: false,
    );
    final match = regex.firstMatch(filename);
    return match?.group(1)?.toUpperCase();
  }

  /// Get download URL for this file.
  String getDownloadUrl(String modelId) {
    return 'https://huggingface.co/$modelId/resolve/main/$path';
  }

  /// Estimate required RAM based on file size.
  /// Generally GGUF models need ~1.2x file size in RAM.
  int get estimatedRamMb => (actualSize * 1.2 / (1024 * 1024)).ceil();

  /// Get formatted file size.
  String get sizeFormatted {
    final bytes = actualSize;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  factory HFModelFileDto.fromJson(Map<String, dynamic> json) =>
      _$HFModelFileDtoFromJson(json);

  Map<String, dynamic> toJson() => _$HFModelFileDtoToJson(this);
}

/// DTO for LFS file info from tree API.
@JsonSerializable()
class HFFileLfsDto {
  const HFFileLfsDto({this.size, this.sha256, this.pointerSize});

  /// File size in bytes.
  final int? size;

  /// SHA256 hash.
  final String? sha256;

  /// Pointer size.
  final int? pointerSize;

  factory HFFileLfsDto.fromJson(Map<String, dynamic> json) =>
      _$HFFileLfsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$HFFileLfsDtoToJson(this);
}
