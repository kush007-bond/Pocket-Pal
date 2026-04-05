/// SharedPreferences storage keys.
class StorageKeys {
  StorageKeys._();

  // User preferences
  static const String themeMode = 'theme_mode';
  static const String locale = 'locale';
  static const String onboardingCompleted = 'onboarding_completed';

  // Model settings
  static const String activeModelId = 'active_model_id';
  static const String modelCatalogLastSync = 'model_catalog_last_sync';
  static const String autoLoadLastModel = 'auto_load_last_model';

  // Chat settings
  static const String defaultSystemPrompt = 'default_system_prompt';
  static const String streamResponses = 'stream_responses';

  // Vision agent
  static const String visionAgentEnabled = 'vision_agent_enabled';
  static const String floatingButtonPosition = 'floating_button_position';

  // Resource limits
  static const String maxRamUsagePercent = 'max_ram_usage_percent';
  static const String enableThermalThrottling = 'enable_thermal_throttling';

  // Privacy
  static const String analyticsEnabled = 'analytics_enabled';
  static const String crashReportingEnabled = 'crash_reporting_enabled';
}
