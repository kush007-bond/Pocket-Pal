import 'package:shared_preferences/shared_preferences.dart';

import 'package:pocket_pal/core/constants/storage_keys.dart';
import 'package:pocket_pal/core/services/service_locator.dart';
import 'package:pocket_pal/domain/repositories/settings_repository.dart';

/// Implementation of SettingsRepository using SharedPreferences.
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl();

  SharedPreferences get _prefs => ServiceLocator.preferences;

  @override
  Future<String?> getString(String key) async {
    return _prefs.getString(key);
  }

  @override
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    return _prefs.getBool(key) ?? defaultValue;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  @override
  Future<int> getInt(String key, {int defaultValue = 0}) async {
    return _prefs.getInt(key) ?? defaultValue;
  }

  @override
  Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  @override
  Future<double> getDouble(String key, {double defaultValue = 0.0}) async {
    return _prefs.getDouble(key) ?? defaultValue;
  }

  @override
  Future<void> setDouble(String key, double value) async {
    await _prefs.setDouble(key, value);
  }

  @override
  Future<List<String>> getStringList(String key) async {
    return _prefs.getStringList(key) ?? [];
  }

  @override
  Future<void> setStringList(String key, List<String> value) async {
    await _prefs.setStringList(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  @override
  Future<bool> containsKey(String key) async {
    return _prefs.containsKey(key);
  }

  @override
  Future<void> clear() async {
    await _prefs.clear();
  }

  // Common settings implementations

  @override
  Future<String> getThemeMode() async {
    return _prefs.getString(StorageKeys.themeMode) ?? 'system';
  }

  @override
  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(StorageKeys.themeMode, mode);
  }

  @override
  Future<String?> getActiveModelId() async {
    return _prefs.getString(StorageKeys.activeModelId);
  }

  @override
  Future<void> setActiveModelId(String? modelId) async {
    if (modelId == null) {
      await _prefs.remove(StorageKeys.activeModelId);
    } else {
      await _prefs.setString(StorageKeys.activeModelId, modelId);
    }
  }

  @override
  Future<bool> isOnboardingCompleted() async {
    return _prefs.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs.setBool(StorageKeys.onboardingCompleted, completed);
  }
}
