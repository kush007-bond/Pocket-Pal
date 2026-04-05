import 'package:pocket_pal/domain/entities/conversation.dart';
import 'package:pocket_pal/domain/entities/message.dart';

/// State for chat operations.
class ChatState {
  const ChatState({
    this.conversations = const [],
    this.activeConversation,
    this.messages = const [],
    this.isLoading = false,
    this.isGenerating = false,
    this.error,
    this.streamingContent = '',
  });

  /// All conversations.
  final List<Conversation> conversations;

  /// Currently active conversation.
  final Conversation? activeConversation;

  /// Messages in the active conversation.
  final List<Message> messages;

  /// Whether conversations are being loaded.
  final bool isLoading;

  /// Whether AI is generating a response.
  final bool isGenerating;

  /// Error message if any.
  final String? error;

  /// Content being streamed during generation.
  final String streamingContent;

  /// Get the last message.
  Message? get lastMessage => messages.isNotEmpty ? messages.last : null;

  /// Check if there's an active conversation.
  bool get hasActiveConversation => activeConversation != null;

  /// Create a copy with updated fields.
  ChatState copyWith({
    List<Conversation>? conversations,
    Conversation? activeConversation,
    List<Message>? messages,
    bool? isLoading,
    bool? isGenerating,
    String? error,
    String? streamingContent,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      activeConversation: activeConversation ?? this.activeConversation,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isGenerating: isGenerating ?? this.isGenerating,
      error: error,
      streamingContent: streamingContent ?? this.streamingContent,
    );
  }

  /// Initial state.
  static const initial = ChatState();
}
