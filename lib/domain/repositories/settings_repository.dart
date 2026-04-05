/// Repository interface for app settings.
abstract class SettingsRepository {
  /// Get a string setting.
  Future<String?> getString(String key);

  /// Set a string setting.
  Future<void> setString(String key, String value);

  /// Get a boolean setting.
  Future<bool> getBool(String key, {bool defaultValue = false});

  /// Set a boolean setting.
  Future<void> setBool(String key, bool value);

  /// Get an integer setting.
  Future<int> getInt(String key, {int defaultValue = 0});

  /// Set an integer setting.
  Future<void> setInt(String key, int value);

  /// Get a double setting.
  Future<double> getDouble(String key, {double defaultValue = 0.0});

  /// Set a double setting.
  Future<void> setDouble(String key, double value);

  /// Get a list of strings setting.
  Future<List<String>> getStringList(String key);

  /// Set a list of strings setting.
  Future<void> setStringList(String key, List<String> value);

  /// Remove a setting.
  Future<void> remove(String key);

  /// Check if a setting exists.
  Future<bool> containsKey(String key);

  /// Clear all settings.
  Future<void> clear();

  // Common settings getters/setters

  /// Get theme mode setting.
  Future<String> getThemeMode();

  /// Set theme mode setting.
  Future<void> setThemeMode(String mode);

  /// Get active model ID.
  Future<String?> getActiveModelId();

  /// Set active model ID.
  Future<void> setActiveModelId(String? modelId);

  /// Check if onboarding is completed.
  Future<bool> isOnboardingCompleted();

  /// Set onboarding completed status.
  Future<void> setOnboardingCompleted(bool completed);
}
