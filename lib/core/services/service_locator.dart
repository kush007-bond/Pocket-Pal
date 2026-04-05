import 'package:shared_preferences/shared_preferences.dart';

import 'package:pocket_pal/core/utils/logger.dart';

/// Service locator for dependency injection.
///
/// Initializes and provides access to core services throughout the app.
class ServiceLocator {
  ServiceLocator._();

  static SharedPreferences? _preferences;
  static bool _initialized = false;

  /// Check if services are initialized.
  static bool get isInitialized => _initialized;

  /// Initialize all core services.
  static Future<void> init() async {
    if (_initialized) {
      AppLogger.w('ServiceLocator already initialized');
      return;
    }

    AppLogger.i('Initializing core services...');

    // Initialize SharedPreferences
    _preferences = await SharedPreferences.getInstance();

    // TODO: Initialize database (Isar)
    // TODO: Initialize other services

    _initialized = true;
    AppLogger.i('Core services initialized successfully');
  }

  /// Get SharedPreferences instance.
  static SharedPreferences get preferences {
    _assertInitialized();
    return _preferences!;
  }

  /// Assert that services are initialized.
  static void _assertInitialized() {
    if (!_initialized) {
      throw StateError(
        'ServiceLocator not initialized. Call ServiceLocator.init() first.',
      );
    }
  }

  /// Reset for testing purposes.
  static void reset() {
    _preferences = null;
    _initialized = false;
  }
}
