/// Domain layer exports.
///
/// Import this file to access all domain components:
/// ```dart
/// import 'package:pocket_pal/domain/domain.dart';
/// ```
library domain;

// Enums
export 'enums/device_tier.dart';
export 'enums/download_status.dart';
export 'enums/message_role.dart';
export 'enums/message_status.dart';
export 'enums/model_format.dart';
export 'enums/model_type.dart';

// Entities
export 'entities/ai_model.dart';
export 'entities/conversation.dart';
export 'entities/device_profile.dart';
export 'entities/message.dart';
export 'entities/screen_capture.dart';

// Repositories
export 'repositories/conversation_repository.dart';
export 'repositories/device_repository.dart';
export 'repositories/model_repository.dart';
export 'repositories/settings_repository.dart';

// Use Cases - Models
export 'use_cases/models/delete_model.dart';
export 'use_cases/models/download_model.dart';
export 'use_cases/models/get_available_models.dart';
export 'use_cases/models/load_model.dart';

// Use Cases - Conversation
export 'use_cases/conversation/create_conversation.dart';
export 'use_cases/conversation/get_conversations.dart';
export 'use_cases/conversation/send_message.dart';

// Use Cases - Device
export 'use_cases/device/check_model_compatibility.dart';
export 'use_cases/device/get_device_profile.dart';

// Use Cases - Vision
export 'use_cases/vision/analyze_image.dart';
export 'use_cases/vision/capture_screen.dart';
