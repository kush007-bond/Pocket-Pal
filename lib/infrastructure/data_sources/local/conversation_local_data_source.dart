import 'package:pocket_pal/domain/entities/conversation.dart';
import 'package:pocket_pal/domain/entities/message.dart';

/// Local data source for conversation operations.
abstract class ConversationLocalDataSource {
  /// Get all conversations.
  Future<List<Conversation>> getAllConversations();

  /// Get a conversation by ID.
  Future<Conversation?> getConversationById(String id);

  /// Create a new conversation.
  Future<void> createConversation(Conversation conversation);

  /// Update a conversation.
  Future<void> updateConversation(Conversation conversation);

  /// Delete a conversation.
  Future<void> deleteConversation(String id);

  /// Get messages for a conversation.
  Future<List<Message>> getMessages(String conversationId);

  /// Add a message to a conversation.
  Future<void> addMessage(Message message);

  /// Update a message.
  Future<void> updateMessage(Message message);

  /// Delete a message.
  Future<void> deleteMessage(String messageId);

  /// Search conversations by title or content.
  Future<List<Conversation>> searchConversations(String query);

  /// Clear all conversations.
  Future<void> clearAll();
}

/// Implementation of ConversationLocalDataSource using Isar.
class ConversationLocalDataSourceImpl implements ConversationLocalDataSource {
  const ConversationLocalDataSourceImpl();

  @override
  Future<List<Conversation>> getAllConversations() async {
    // TODO: Implement with Isar
    return [];
  }

  @override
  Future<Conversation?> getConversationById(String id) async {
    // TODO: Implement with Isar
    return null;
  }

  @override
  Future<void> createConversation(Conversation conversation) async {
    // TODO: Implement with Isar
  }

  @override
  Future<void> updateConversation(Conversation conversation) async {
    // TODO: Implement with Isar
  }

  @override
  Future<void> deleteConversation(String id) async {
    // TODO: Implement with Isar
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    // TODO: Implement with Isar
    return [];
  }

  @override
  Future<void> addMessage(Message message) async {
    // TODO: Implement with Isar
  }

  @override
  Future<void> updateMessage(Message message) async {
    // TODO: Implement with Isar
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    // TODO: Implement with Isar
  }

  @override
  Future<List<Conversation>> searchConversations(String query) async {
    // TODO: Implement with Isar
    return [];
  }

  @override
  Future<void> clearAll() async {
    // TODO: Implement with Isar
  }
}
