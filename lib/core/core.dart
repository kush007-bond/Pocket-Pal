/// Core module exports.
///
/// Import this file to access all core utilities:
/// ```dart
/// import 'package:pocket_pal/core/core.dart';
/// ```
library core;

// Config
export 'config/app_config.dart';
export 'config/environment.dart';

// Constants
export 'constants/app_constants.dart';
export 'constants/api_endpoints.dart';
export 'constants/storage_keys.dart';

// Errors
export 'errors/exceptions.dart';
export 'errors/failures.dart';

// Utils
export 'utils/extensions.dart';
export 'utils/logger.dart';
export 'utils/validators.dart';

// Services
export 'services/service_locator.dart';
