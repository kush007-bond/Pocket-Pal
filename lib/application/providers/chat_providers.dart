import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/application/state/chat_state.dart';
import 'package:pocket_pal/domain/entities/conversation.dart';
import 'package:pocket_pal/domain/entities/message.dart';
import 'package:pocket_pal/domain/entities/screen_capture.dart';
import 'package:pocket_pal/domain/enums/message_role.dart';
import 'package:pocket_pal/domain/enums/message_status.dart';
import 'package:pocket_pal/domain/repositories/conversation_repository.dart';
import 'package:pocket_pal/infrastructure/data_sources/local/conversation_local_data_source.dart';
import 'package:pocket_pal/infrastructure/repositories/conversation_repository_impl.dart';
import 'package:uuid/uuid.dart';

/// Provider for conversation local data source.
final conversationLocalDataSourceProvider =
    Provider<ConversationLocalDataSource>((ref) {
      return const ConversationLocalDataSourceImpl();
    });

/// Provider for the conversation repository.
final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  return ConversationRepositoryImpl(
    localDataSource: ref.watch(conversationLocalDataSourceProvider),
  );
});

/// Provider for all conversations.
final conversationsProvider = FutureProvider<List<Conversation>>((ref) async {
  final repository = ref.watch(conversationRepositoryProvider);
  return repository.getAllConversations();
});

/// Provider for chat state (stateful).
final chatStateProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref.watch(conversationRepositoryProvider));
});

/// Chat state notifier.
class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier(this._repository) : super(ChatState.initial);

  final ConversationRepository _repository;

  /// Load all conversations.
  Future<void> loadConversations() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final conversations = await _repository.getAllConversations();
      state = state.copyWith(conversations: conversations, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Create a new conversation.
  Future<Conversation> createConversation({
    String title = 'New Chat',
    String? modelId,
  }) async {
    final conversation = await _repository.createConversation(
      title: title,
      modelId: modelId,
    );
    await loadConversations();
    return conversation;
  }

  /// Set active conversation.
  Future<void> setActiveConversation(String conversationId) async {
    try {
      final conversation = await _repository.getConversationById(
        conversationId,
      );
      if (conversation != null) {
        final messages = await _repository.getMessages(conversationId);
        state = state.copyWith(
          activeConversation: conversation,
          messages: messages,
        );
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Send a message.
  Future<void> sendMessage(
    String content, {
    ScreenCapture? screenContext,
  }) async {
    if (state.activeConversation == null) return;

    final message = Message(
      id: const Uuid().v4(),
      conversationId: state.activeConversation!.id,
      role: MessageRole.user,
      content: content,
      timestamp: DateTime.now(),
      screenContext: screenContext,
      status: MessageStatus.sent,
    );

    await _repository.addMessage(
      conversationId: state.activeConversation!.id,
      message: message,
    );

    state = state.copyWith(messages: [...state.messages, message]);

    // TODO: Trigger AI response generation
    state = state.copyWith(isGenerating: true);

    // Placeholder for AI generation
    await Future.delayed(const Duration(seconds: 1));

    final response = Message(
      id: const Uuid().v4(),
      conversationId: state.activeConversation!.id,
      role: MessageRole.assistant,
      content:
          'This is a placeholder response. The inference engine is not yet connected.',
      timestamp: DateTime.now(),
      status: MessageStatus.complete,
    );

    await _repository.addMessage(
      conversationId: state.activeConversation!.id,
      message: response,
    );

    state = state.copyWith(
      messages: [...state.messages, response],
      isGenerating: false,
    );
  }

  /// Delete a conversation.
  Future<void> deleteConversation(String id) async {
    await _repository.deleteConversation(id);
    if (state.activeConversation?.id == id) {
      state = state.copyWith(activeConversation: null, messages: []);
    }
    await loadConversations();
  }

  /// Clear active conversation.
  void clearActiveConversation() {
    state = state.copyWith(activeConversation: null, messages: []);
  }

  /// Clear error.
  void clearError() {
    state = state.copyWith(error: null);
  }
}
