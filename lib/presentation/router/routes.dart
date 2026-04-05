/// Route path constants.
class Routes {
  Routes._();

  // Root routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';

  // Main feature routes
  static const String modelHub = '/models';
  static const String modelDetails = '/models/:id';
  static const String chat = '/chat';
  static const String chatConversation = '/chat/:id';
  static const String vision = '/vision';
  static const String settings = '/settings';

  // Settings sub-routes
  static const String settingsAppearance = '/settings/appearance';
  static const String settingsStorage = '/settings/storage';
  static const String settingsAbout = '/settings/about';

  // Helper to create model details path
  static String modelDetailsPath(String id) => '/models/$id';

  // Helper to create chat conversation path
  static String chatConversationPath(String id) => '/chat/$id';
}
