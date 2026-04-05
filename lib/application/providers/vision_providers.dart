import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/application/state/vision_state.dart';

/// Provider for vision state (stateful).
final visionStateProvider = StateNotifierProvider<VisionNotifier, VisionState>((
  ref,
) {
  return VisionNotifier();
});

/// Vision state notifier.
class VisionNotifier extends StateNotifier<VisionState> {
  VisionNotifier() : super(VisionState.initial);

  /// Request screen capture permission.
  Future<bool> requestPermission() async {
    state = state.copyWith(status: VisionAgentStatus.requestingPermission);

    try {
      // TODO: Implement via platform screen capture service
      await Future.delayed(const Duration(seconds: 1));

      // Placeholder - assume permission granted
      state = state.copyWith(
        status: VisionAgentStatus.idle,
        hasPermission: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VisionAgentStatus.error,
        error: e.toString(),
        hasPermission: false,
      );
      return false;
    }
  }

  /// Capture and analyze screen.
  Future<void> captureAndAnalyze(String query) async {
    if (!state.hasPermission) {
      final granted = await requestPermission();
      if (!granted) return;
    }

    state = state.copyWith(status: VisionAgentStatus.capturing, error: null);

    try {
      // TODO: Capture screen via platform service
      await Future.delayed(const Duration(milliseconds: 500));

      state = state.copyWith(status: VisionAgentStatus.analyzing);

      // TODO: Analyze via inference engine
      await Future.delayed(const Duration(seconds: 1));

      // Placeholder result
      state = state.copyWith(
        status: VisionAgentStatus.ready,
        analysisResult:
            'Screen analysis placeholder. Vision agent not yet connected.',
      );
    } catch (e) {
      state = state.copyWith(
        status: VisionAgentStatus.error,
        error: e.toString(),
      );
    }
  }

  /// Toggle overlay visibility.
  void toggleOverlay() {
    state = state.copyWith(isOverlayVisible: !state.isOverlayVisible);
  }

  /// Show overlay.
  void showOverlay() {
    state = state.copyWith(isOverlayVisible: true);
  }

  /// Hide overlay.
  void hideOverlay() {
    state = state.copyWith(isOverlayVisible: false);
  }

  /// Clear result.
  void clearResult() {
    state = state.copyWith(
      status: VisionAgentStatus.idle,
      analysisResult: null,
      capture: null,
    );
  }

  /// Clear error.
  void clearError() {
    state = state.copyWith(status: VisionAgentStatus.idle, error: null);
  }
}
