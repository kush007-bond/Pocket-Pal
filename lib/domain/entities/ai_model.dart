import 'package:equatable/equatable.dart';

import 'package:pocket_pal/domain/enums/model_type.dart';
import 'package:pocket_pal/domain/enums/model_format.dart';
import 'package:pocket_pal/domain/enums/download_status.dart';

/// AI Model entity representing a downloadable/loaded AI model.
class AIModel extends Equatable {
  const AIModel({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.format,
    required this.parameterCount,
    required this.fileSizeBytes,
    required this.requiredRamMb,
    required this.quantization,
    required this.downloadUrl,
    required this.checksum,
    this.knowledgeCutoff,
    this.capabilities = const [],
    this.limitations = const [],
    this.status = DownloadStatus.notDownloaded,
    this.downloadProgress = 0.0,
    this.localPath,
    this.author,
    this.license,
    this.contextLength = 4096,
  });

  /// Unique identifier for the model.
  final String id;

  /// Display name of the model.
  final String name;

  /// Description of the model's capabilities.
  final String description;

  /// Type of model (LLM, Vision, Multimodal, Embedding).
  final ModelType type;

  /// File format of the model.
  final ModelFormat format;

  /// Number of parameters in billions.
  final double parameterCount;

  /// Size of the model file in bytes.
  final int fileSizeBytes;

  /// Required RAM in megabytes to run the model.
  final int requiredRamMb;

  /// Quantization level (e.g., Q4_K_M, Q5_K_S).
  final String quantization;

  /// URL to download the model.
  final String downloadUrl;

  /// SHA256 checksum for verification.
  final String checksum;

  /// Knowledge cutoff date.
  final DateTime? knowledgeCutoff;

  /// List of model capabilities.
  final List<String> capabilities;

  /// List of model limitations.
  final List<String> limitations;

  /// Current download status.
  final DownloadStatus status;

  /// Download progress (0.0 to 1.0).
  final double downloadProgress;

  /// Local file path when downloaded.
  final String? localPath;

  /// Model author/organization.
  final String? author;

  /// License information.
  final String? license;

  /// Context window length.
  final int contextLength;

  /// Whether the model is downloaded and ready to use.
  bool get isDownloaded =>
      status == DownloadStatus.downloaded && localPath != null;

  /// Whether the model is currently being downloaded.
  bool get isDownloading => status == DownloadStatus.downloading;

  /// File size formatted as human-readable string.
  String get fileSizeFormatted {
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    if (fileSizeBytes < 1024 * 1024 * 1024) {
      return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// Parameter count formatted as human-readable string.
  String get parameterCountFormatted => '${parameterCount}B';

  /// Create a copy with updated fields.
  AIModel copyWith({
    String? id,
    String? name,
    String? description,
    ModelType? type,
    ModelFormat? format,
    double? parameterCount,
    int? fileSizeBytes,
    int? requiredRamMb,
    String? quantization,
    String? downloadUrl,
    String? checksum,
    DateTime? knowledgeCutoff,
    List<String>? capabilities,
    List<String>? limitations,
    DownloadStatus? status,
    double? downloadProgress,
    String? localPath,
    String? author,
    String? license,
    int? contextLength,
  }) {
    return AIModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      format: format ?? this.format,
      parameterCount: parameterCount ?? this.parameterCount,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      requiredRamMb: requiredRamMb ?? this.requiredRamMb,
      quantization: quantization ?? this.quantization,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      checksum: checksum ?? this.checksum,
      knowledgeCutoff: knowledgeCutoff ?? this.knowledgeCutoff,
      capabilities: capabilities ?? this.capabilities,
      limitations: limitations ?? this.limitations,
      status: status ?? this.status,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      localPath: localPath ?? this.localPath,
      author: author ?? this.author,
      license: license ?? this.license,
      contextLength: contextLength ?? this.contextLength,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    type,
    format,
    parameterCount,
    fileSizeBytes,
    requiredRamMb,
    quantization,
    downloadUrl,
    checksum,
    knowledgeCutoff,
    capabilities,
    limitations,
    status,
    downloadProgress,
    localPath,
    author,
    license,
    contextLength,
  ];
}
