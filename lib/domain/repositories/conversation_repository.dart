import 'package:pocket_pal/domain/entities/conversation.dart';
import 'package:pocket_pal/domain/entities/message.dart';

/// Repository interface for conversation operations.
abstract class ConversationRepository {
  /// Get all conversations.
  Future<List<Conversation>> getAllConversations();

  /// Get a specific conversation by ID.
  Future<Conversation?> getConversationById(String id);

  /// Create a new conversation.
  Future<Conversation> createConversation({
    required String title,
    String? modelId,
  });

  /// Update a conversation.
  Future<void> updateConversation(Conversation conversation);

  /// Delete a conversation.
  Future<void> deleteConversation(String id);

  /// Add a message to a conversation.
  Future<Message> addMessage({
    required String conversationId,
    required Message message,
  });

  /// Update a message.
  Future<void> updateMessage(Message message);

  /// Delete a message.
  Future<void> deleteMessage(String messageId);

  /// Get messages for a conversation.
  Future<List<Message>> getMessages(String conversationId);

  /// Search conversations by query.
  Future<List<Conversation>> searchConversations(String query);

  /// Pin a conversation.
  Future<void> pinConversation(String id, bool isPinned);

  /// Archive a conversation.
  Future<void> archiveConversation(String id, bool isArchived);

  /// Clear all conversations.
  Future<void> clearAllConversations();
}
