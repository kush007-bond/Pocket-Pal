import 'package:pocket_pal/domain/entities/conversation.dart';
import 'package:pocket_pal/domain/entities/message.dart';
import 'package:pocket_pal/domain/repositories/conversation_repository.dart';
import 'package:pocket_pal/infrastructure/data_sources/local/conversation_local_data_source.dart';
import 'package:uuid/uuid.dart';

/// Implementation of ConversationRepository.
class ConversationRepositoryImpl implements ConversationRepository {
  const ConversationRepositoryImpl({
    required ConversationLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  final ConversationLocalDataSource _localDataSource;

  @override
  Future<List<Conversation>> getAllConversations() async {
    return _localDataSource.getAllConversations();
  }

  @override
  Future<Conversation?> getConversationById(String id) async {
    return _localDataSource.getConversationById(id);
  }

  @override
  Future<Conversation> createConversation({
    required String title,
    String? modelId,
  }) async {
    final now = DateTime.now();
    final conversation = Conversation(
      id: const Uuid().v4(),
      title: title,
      createdAt: now,
      updatedAt: now,
      modelId: modelId,
    );

    await _localDataSource.createConversation(conversation);
    return conversation;
  }

  @override
  Future<void> updateConversation(Conversation conversation) async {
    await _localDataSource.updateConversation(conversation);
  }

  @override
  Future<void> deleteConversation(String id) async {
    await _localDataSource.deleteConversation(id);
  }

  @override
  Future<Message> addMessage({
    required String conversationId,
    required Message message,
  }) async {
    await _localDataSource.addMessage(message);

    // Update conversation's updatedAt
    final conversation = await _localDataSource.getConversationById(
      conversationId,
    );
    if (conversation != null) {
      await _localDataSource.updateConversation(
        conversation.copyWith(updatedAt: DateTime.now()),
      );
    }

    return message;
  }

  @override
  Future<void> updateMessage(Message message) async {
    await _localDataSource.updateMessage(message);
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    await _localDataSource.deleteMessage(messageId);
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    return _localDataSource.getMessages(conversationId);
  }

  @override
  Future<List<Conversation>> searchConversations(String query) async {
    return _localDataSource.searchConversations(query);
  }

  @override
  Future<void> pinConversation(String id, bool isPinned) async {
    final conversation = await _localDataSource.getConversationById(id);
    if (conversation != null) {
      await _localDataSource.updateConversation(
        conversation.copyWith(isPinned: isPinned),
      );
    }
  }

  @override
  Future<void> archiveConversation(String id, bool isArchived) async {
    final conversation = await _localDataSource.getConversationById(id);
    if (conversation != null) {
      await _localDataSource.updateConversation(
        conversation.copyWith(isArchived: isArchived),
      );
    }
  }

  @override
  Future<void> clearAllConversations() async {
    await _localDataSource.clearAll();
  }
}
