import 'package:pocket_pal/domain/entities/huggingface_model.dart';
import 'package:pocket_pal/domain/entities/huggingface_model_file.dart';
import 'package:pocket_pal/domain/enums/hf_enums.dart';

/// Size filter options.
enum SizeFilter {
  all('All Sizes', null, null),
  tiny('< 1 GB', 0, 1024),
  small('1-3 GB', 1024, 3072),
  medium('3-5 GB', 3072, 5120),
  large('> 5 GB', 5120, null);

  const SizeFilter(this.displayName, this.minMb, this.maxMb);

  final String displayName;
  final int? minMb;
  final int? maxMb;

  bool matches(int? sizeMb) {
    if (sizeMb == null) return true;
    if (this == all) return true;
    if (minMb != null && sizeMb < minMb!) return false;
    if (maxMb != null && sizeMb > maxMb!) return false;
    return true;
  }
}

/// RAM filter options.
enum RamFilter {
  all('All RAM', null, null),
  low('< 2 GB', 0, 2048),
  medium('2-4 GB', 2048, 4096),
  high('4-8 GB', 4096, 8192),
  veryHigh('> 8 GB', 8192, null);

  const RamFilter(this.displayName, this.minMb, this.maxMb);

  final String displayName;
  final int? minMb;
  final int? maxMb;

  bool matches(int? ramMb) {
    if (ramMb == null) return true;
    if (this == all) return true;
    if (minMb != null && ramMb < minMb!) return false;
    if (maxMb != null && ramMb > maxMb!) return false;
    return true;
  }
}

/// Download info for tracking active downloads.
class DownloadInfo {
  const DownloadInfo({
    required this.modelId,
    required this.modelName,
    required this.filename,
    required this.totalBytes,
    this.progress = 0.0,
  });

  final String modelId;
  final String modelName;
  final String filename;
  final int totalBytes;
  final double progress;

  DownloadInfo copyWith({double? progress}) {
    return DownloadInfo(
      modelId: modelId,
      modelName: modelName,
      filename: filename,
      totalBytes: totalBytes,
      progress: progress ?? this.progress,
    );
  }
}

/// Info about a downloaded model file on disk.
class DownloadedModelInfo {
  const DownloadedModelInfo({
    required this.filename,
    required this.filePath,
    required this.sizeBytes,
    required this.downloadedAt,
  });

  final String filename;
  final String filePath;
  final int sizeBytes;
  final DateTime downloadedAt;

  /// Get formatted file size.
  String get sizeFormatted {
    if (sizeBytes >= 1073741824) {
      return '${(sizeBytes / 1073741824).toStringAsFixed(2)} GB';
    }
    if (sizeBytes >= 1048576) {
      return '${(sizeBytes / 1048576).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
  }
}

/// State for HuggingFace model browsing.
class HuggingFaceState {
  const HuggingFaceState({
    this.models = const [],
    this.isLoading = false,
    this.isLoadingFiles = false,
    this.error,
    this.searchQuery,
    this.selectedTask,
    this.sortOrder = HFSortOrder.trending,
    this.sizeFilter = SizeFilter.all,
    this.ramFilter = RamFilter.all,
    this.selectedModel,
    this.selectedModelFiles,
    this.downloadProgress = const {},
    this.downloadingFiles = const {},
    this.activeDownloads = const {},
  });

  /// List of search results.
  final List<HuggingFaceModel> models;

  /// Whether models are being loaded.
  final bool isLoading;

  /// Whether model files are being loaded.
  final bool isLoadingFiles;

  /// Error message if any.
  final String? error;

  /// Current search query.
  final String? searchQuery;

  /// Selected task filter.
  final HFModelTask? selectedTask;

  /// Current sort order.
  final HFSortOrder sortOrder;

  /// Size filter.
  final SizeFilter sizeFilter;

  /// RAM filter.
  final RamFilter ramFilter;

  /// Currently selected model for detail view.
  final HuggingFaceModel? selectedModel;

  /// Files for the selected model.
  final List<HuggingFaceModelFile>? selectedModelFiles;

  /// Download progress by filename (0.0 to 1.0).
  final Map<String, double> downloadProgress;

  /// Set of currently downloading filenames.
  final Set<String> downloadingFiles;

  /// Active downloads with full info.
  final Map<String, DownloadInfo> activeDownloads;

  /// Check if a file is being downloaded.
  bool isDownloading(String filename) => downloadingFiles.contains(filename);

  /// Get download progress for a file.
  double getProgress(String filename) => downloadProgress[filename] ?? 0.0;

  /// Check if any file for a model is downloading (for model cards).
  bool isModelDownloading(String modelId) {
    return activeDownloads.values.any((info) => info.modelId == modelId);
  }

  /// Get download progress for any file of a model (for model cards).
  double getModelProgress(String modelId) {
    final download = activeDownloads.values
        .where((info) => info.modelId == modelId)
        .firstOrNull;
    return download?.progress ?? 0.0;
  }

  /// Check if there are any active downloads.
  bool get hasActiveDownloads => downloadingFiles.isNotEmpty;

  /// Get list of active download infos.
  List<DownloadInfo> get activeDownloadsList => activeDownloads.values.toList();

  /// Create a copy with updated fields.
  HuggingFaceState copyWith({
    List<HuggingFaceModel>? models,
    bool? isLoading,
    bool? isLoadingFiles,
    String? error,
    String? searchQuery,
    HFModelTask? selectedTask,
    HFSortOrder? sortOrder,
    SizeFilter? sizeFilter,
    RamFilter? ramFilter,
    HuggingFaceModel? selectedModel,
    List<HuggingFaceModelFile>? selectedModelFiles,
    Map<String, double>? downloadProgress,
    Set<String>? downloadingFiles,
    Map<String, DownloadInfo>? activeDownloads,
    bool clearError = false,
    bool clearSelectedTask = false,
    bool clearSelectedModel = false,
    bool clearSelectedModelFiles = false,
  }) {
    return HuggingFaceState(
      models: models ?? this.models,
      isLoading: isLoading ?? this.isLoading,
      isLoadingFiles: isLoadingFiles ?? this.isLoadingFiles,
      error: clearError ? null : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTask: clearSelectedTask
          ? null
          : (selectedTask ?? this.selectedTask),
      sortOrder: sortOrder ?? this.sortOrder,
      sizeFilter: sizeFilter ?? this.sizeFilter,
      ramFilter: ramFilter ?? this.ramFilter,
      selectedModel: clearSelectedModel
          ? null
          : (selectedModel ?? this.selectedModel),
      selectedModelFiles: clearSelectedModelFiles
          ? null
          : (selectedModelFiles ?? this.selectedModelFiles),
      downloadProgress: downloadProgress ?? this.downloadProgress,
      downloadingFiles: downloadingFiles ?? this.downloadingFiles,
      activeDownloads: activeDownloads ?? this.activeDownloads,
    );
  }

  /// Initial state.
  static const initial = HuggingFaceState();
}
