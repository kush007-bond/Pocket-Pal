import 'package:equatable/equatable.dart';

import 'package:pocket_pal/domain/entities/message.dart';
import 'package:pocket_pal/domain/enums/message_role.dart';

/// Conversation entity representing a chat conversation.
class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.modelId,
    this.messages = const [],
    this.isPinned = false,
    this.isArchived = false,
  });

  /// Unique identifier for the conversation.
  final String id;

  /// Title/name of the conversation.
  final String title;

  /// When the conversation was created.
  final DateTime createdAt;

  /// When the conversation was last updated.
  final DateTime updatedAt;

  /// ID of the model used in this conversation.
  final String? modelId;

  /// List of messages in this conversation.
  final List<Message> messages;

  /// Whether this conversation is pinned.
  final bool isPinned;

  /// Whether this conversation is archived.
  final bool isArchived;

  /// Get the most recent message.
  Message? get lastMessage => messages.isNotEmpty ? messages.last : null;

  /// Get the message count.
  int get messageCount => messages.length;

  /// Get user message count.
  int get userMessageCount =>
      messages.where((m) => m.role == MessageRole.user).length;

  /// Create a copy with updated fields.
  Conversation copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? modelId,
    List<Message>? messages,
    bool? isPinned,
    bool? isArchived,
  }) {
    return Conversation(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      modelId: modelId ?? this.modelId,
      messages: messages ?? this.messages,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    createdAt,
    updatedAt,
    modelId,
    messages,
    isPinned,
    isArchived,
  ];
}
