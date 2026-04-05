import 'package:equatable/equatable.dart';

import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';

/// Domain entity representing a HuggingFace model.
class HuggingFaceModel extends Equatable {
  const HuggingFaceModel({
    required this.modelId,
    required this.author,
    required this.name,
    this.description,
    this.downloads = 0,
    this.likes = 0,
    this.tags = const [],
    this.task,
    this.lastModified,
    this.ggufFiles = const [],
  });

  /// Full model ID (e.g., "TheBloke/Llama-2-7B-GGUF").
  final String modelId;

  /// Author/organization name.
  final String author;

  /// Model name (without author prefix).
  final String name;

  /// Model description.
  final String? description;

  /// Total download count.
  final int downloads;

  /// Total like count.
  final int likes;

  /// Model tags.
  final List<String> tags;

  /// Pipeline task type.
  final HFModelTask? task;

  /// Last modification date.
  final DateTime? lastModified;

  /// Available GGUF files.
  final List<HuggingFaceModelFile> ggufFiles;

  /// Check if model has GGUF files.
  bool get hasGGUF => ggufFiles.isNotEmpty;

  /// Get recommended file (smallest Q4 variant or smallest overall).
  HuggingFaceModelFile? get recommendedFile {
    if (ggufFiles.isEmpty) return null;

    // Try to find smallest Q4 variant
    final q4Files = ggufFiles.where(
      (f) => f.quantization?.toUpperCase().startsWith('Q4') ?? false,
    );
    if (q4Files.isNotEmpty) {
      return q4Files.reduce((a, b) => a.sizeBytes < b.sizeBytes ? a : b);
    }

    // Fall back to smallest file
    return ggufFiles.reduce((a, b) => a.sizeBytes < b.sizeBytes ? a : b);
  }

  /// Get smallest file.
  HuggingFaceModelFile? get smallestFile {
    if (ggufFiles.isEmpty) return null;
    return ggufFiles.reduce((a, b) => a.sizeBytes < b.sizeBytes ? a : b);
  }

  /// Format downloads for display (e.g., "1.2M").
  String get downloadsFormatted {
    if (downloads >= 1000000) {
      return '${(downloads / 1000000).toStringAsFixed(1)}M';
    }
    if (downloads >= 1000) {
      return '${(downloads / 1000).toStringAsFixed(1)}K';
    }
    return downloads.toString();
  }

  /// Format likes for display.
  String get likesFormatted {
    if (likes >= 1000000) {
      return '${(likes / 1000000).toStringAsFixed(1)}M';
    }
    if (likes >= 1000) {
      return '${(likes / 1000).toStringAsFixed(1)}K';
    }
    return likes.toString();
  }

  /// HuggingFace model page URL.
  String get hfUrl => 'https://huggingface.co/$modelId';

  /// Create a copy with updated fields.
  HuggingFaceModel copyWith({
    String? modelId,
    String? author,
    String? name,
    String? description,
    int? downloads,
    int? likes,
    List<String>? tags,
    HFModelTask? task,
    DateTime? lastModified,
    List<HuggingFaceModelFile>? ggufFiles,
  }) {
    return HuggingFaceModel(
      modelId: modelId ?? this.modelId,
      author: author ?? this.author,
      name: name ?? this.name,
      description: description ?? this.description,
      downloads: downloads ?? this.downloads,
      likes: likes ?? this.likes,
      tags: tags ?? this.tags,
      task: task ?? this.task,
      lastModified: lastModified ?? this.lastModified,
      ggufFiles: ggufFiles ?? this.ggufFiles,
    );
  }

  @override
  List<Object?> get props => [
    modelId,
    author,
    name,
    description,
    downloads,
    likes,
    tags,
    task,
    lastModified,
    ggufFiles,
  ];
}
