import 'package:pocket_pal/domain/entities/conversation.dart';
import 'package:pocket_pal/domain/repositories/conversation_repository.dart';

/// Use case for getting conversations.
class GetConversationsUseCase {
  const GetConversationsUseCase(this._repository);

  final ConversationRepository _repository;

  /// Get all conversations.
  Future<List<Conversation>> call() async {
    return _repository.getAllConversations();
  }

  /// Get a specific conversation by ID.
  Future<Conversation?> getById(String id) async {
    return _repository.getConversationById(id);
  }

  /// Search conversations.
  Future<List<Conversation>> search(String query) async {
    return _repository.searchConversations(query);
  }
}
