/// Message role enumeration.
///
/// Defines the role of a message in a conversation.
enum MessageRole {
  /// Message from the user
  user,

  /// Message from the AI assistant
  assistant,

  /// System message/prompt
  system,
}

/// Extension methods for [MessageRole].
extension MessageRoleExtension on MessageRole {
  /// Display name for the role.
  String get displayName {
    switch (this) {
      case MessageRole.user:
        return 'User';
      case MessageRole.assistant:
        return 'Assistant';
      case MessageRole.system:
        return 'System';
    }
  }

  /// Whether this role is from the user.
  bool get isUser => this == MessageRole.user;

  /// Whether this role is from the assistant.
  bool get isAssistant => this == MessageRole.assistant;

  /// Whether this role is a system message.
  bool get isSystem => this == MessageRole.system;

  /// Convert to chat template format.
  String get templateName {
    switch (this) {
      case MessageRole.user:
        return 'user';
      case MessageRole.assistant:
        return 'assistant';
      case MessageRole.system:
        return 'system';
    }
  }
}
