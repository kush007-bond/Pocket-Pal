import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/domain/repositories/settings_repository.dart';
import 'package:pocket_pal/infrastructure/repositories/settings_repository_impl.dart';

/// Provider for the settings repository.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return const SettingsRepositoryImpl();
});

/// Provider for theme mode.
final themeModeProvider = FutureProvider<ThemeMode>((ref) async {
  final repository = ref.watch(settingsRepositoryProvider);
  final mode = await repository.getThemeMode();

  switch (mode) {
    case 'dark':
      return ThemeMode.dark;
    case 'light':
      return ThemeMode.light;
    default:
      return ThemeMode.system;
  }
});

/// Provider for onboarding status.
final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.isOnboardingCompleted();
});

/// Provider for active model ID.
final activeModelIdProvider = FutureProvider<String?>((ref) async {
  final repository = ref.watch(settingsRepositoryProvider);
  return repository.getActiveModelId();
});

/// Settings controller for updating settings.
class SettingsController {
  const SettingsController(this._repository);

  final SettingsRepository _repository;

  /// Set theme mode.
  Future<void> setThemeMode(ThemeMode mode) async {
    String modeString;
    switch (mode) {
      case ThemeMode.dark:
        modeString = 'dark';
        break;
      case ThemeMode.light:
        modeString = 'light';
        break;
      case ThemeMode.system:
        modeString = 'system';
        break;
    }
    await _repository.setThemeMode(modeString);
  }

  /// Complete onboarding.
  Future<void> completeOnboarding() async {
    await _repository.setOnboardingCompleted(true);
  }

  /// Set active model.
  Future<void> setActiveModel(String? modelId) async {
    await _repository.setActiveModelId(modelId);
  }
}

/// Provider for settings controller.
final settingsControllerProvider = Provider<SettingsController>((ref) {
  return SettingsController(ref.watch(settingsRepositoryProvider));
});
