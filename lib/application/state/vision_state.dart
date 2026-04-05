import 'package:pocket_pal/domain/entities/screen_capture.dart';

/// State for vision agent operations.
enum VisionAgentStatus {
  /// Vision agent is idle
  idle,

  /// Requesting screen capture permission
  requestingPermission,

  /// Capturing screen
  capturing,

  /// Analyzing captured screen
  analyzing,

  /// Ready with analysis result
  ready,

  /// Error occurred
  error,
}

/// State for vision agent operations.
class VisionState {
  const VisionState({
    this.status = VisionAgentStatus.idle,
    this.capture,
    this.analysisResult,
    this.error,
    this.isOverlayVisible = false,
    this.hasPermission = false,
  });

  /// Current status of the vision agent.
  final VisionAgentStatus status;

  /// Latest screen capture.
  final ScreenCapture? capture;

  /// Analysis result text.
  final String? analysisResult;

  /// Error message if any.
  final String? error;

  /// Whether the floating overlay is visible.
  final bool isOverlayVisible;

  /// Whether screen capture permission is granted.
  final bool hasPermission;

  /// Check if capture is in progress.
  bool get isCapturing =>
      status == VisionAgentStatus.capturing ||
      status == VisionAgentStatus.analyzing;

  /// Check if result is available.
  bool get hasResult => analysisResult != null && analysisResult!.isNotEmpty;

  /// Create a copy with updated fields.
  VisionState copyWith({
    VisionAgentStatus? status,
    ScreenCapture? capture,
    String? analysisResult,
    String? error,
    bool? isOverlayVisible,
    bool? hasPermission,
  }) {
    return VisionState(
      status: status ?? this.status,
      capture: capture ?? this.capture,
      analysisResult: analysisResult ?? this.analysisResult,
      error: error,
      isOverlayVisible: isOverlayVisible ?? this.isOverlayVisible,
      hasPermission: hasPermission ?? this.hasPermission,
    );
  }

  /// Initial state.
  static const initial = VisionState();
}
