import 'package:equatable/equatable.dart';

import 'package:pocket_pal/domain/enums/message_role.dart';
import 'package:pocket_pal/domain/enums/message_status.dart';
import 'package:pocket_pal/domain/entities/screen_capture.dart';

/// Message entity representing a single message in a conversation.
class Message extends Equatable {
  const Message({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.timestamp,
    this.screenContext,
    this.status = MessageStatus.complete,
    this.tokenCount,
    this.generationTimeMs,
  });

  /// Unique identifier for the message.
  final String id;

  /// ID of the conversation this message belongs to.
  final String conversationId;

  /// Role of the message sender.
  final MessageRole role;

  /// Content of the message.
  final String content;

  /// When the message was created.
  final DateTime timestamp;

  /// Screen capture context if this message was sent with a screenshot.
  final ScreenCapture? screenContext;

  /// Current status of the message.
  final MessageStatus status;

  /// Number of tokens in the message.
  final int? tokenCount;

  /// Time taken to generate response in milliseconds.
  final int? generationTimeMs;

  /// Whether this message has screen context.
  bool get hasScreenContext => screenContext != null;

  /// Whether this message is from the user.
  bool get isUserMessage => role.isUser;

  /// Whether this message is from the assistant.
  bool get isAssistantMessage => role.isAssistant;

  /// Whether this message is a system message.
  bool get isSystemMessage => role.isSystem;

  /// Create a copy with updated fields.
  Message copyWith({
    String? id,
    String? conversationId,
    MessageRole? role,
    String? content,
    DateTime? timestamp,
    ScreenCapture? screenContext,
    MessageStatus? status,
    int? tokenCount,
    int? generationTimeMs,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      screenContext: screenContext ?? this.screenContext,
      status: status ?? this.status,
      tokenCount: tokenCount ?? this.tokenCount,
      generationTimeMs: generationTimeMs ?? this.generationTimeMs,
    );
  }

  @override
  List<Object?> get props => [
    id,
    conversationId,
    role,
    content,
    timestamp,
    screenContext,
    status,
    tokenCount,
    generationTimeMs,
  ];
}
