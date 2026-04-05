/// Download status enumeration.
///
/// Represents the download state of a model.
enum DownloadStatus {
  /// Model is not downloaded
  notDownloaded,

  /// Model is currently being downloaded
  downloading,

  /// Model has been successfully downloaded
  downloaded,

  /// Model download failed
  failed,

  /// Download was paused
  paused,

  /// Download is queued
  queued,
}

/// Extension methods for [DownloadStatus].
extension DownloadStatusExtension on DownloadStatus {
  /// Whether the model is available for use.
  bool get isAvailable => this == DownloadStatus.downloaded;

  /// Whether the model is being downloaded.
  bool get isInProgress =>
      this == DownloadStatus.downloading || this == DownloadStatus.queued;

  /// Whether the download can be started.
  bool get canStart =>
      this == DownloadStatus.notDownloaded || this == DownloadStatus.failed;

  /// Whether the download can be paused.
  bool get canPause => this == DownloadStatus.downloading;

  /// Whether the download can be resumed.
  bool get canResume => this == DownloadStatus.paused;

  /// Display name for the status.
  String get displayName {
    switch (this) {
      case DownloadStatus.notDownloaded:
        return 'Not Downloaded';
      case DownloadStatus.downloading:
        return 'Downloading';
      case DownloadStatus.downloaded:
        return 'Downloaded';
      case DownloadStatus.failed:
        return 'Failed';
      case DownloadStatus.paused:
        return 'Paused';
      case DownloadStatus.queued:
        return 'Queued';
    }
  }
}
