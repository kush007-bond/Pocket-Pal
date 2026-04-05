import 'package:pocket_pal/domain/entities/conversation.dart';
import 'package:pocket_pal/domain/repositories/conversation_repository.dart';

/// Use case for creating a new conversation.
class CreateConversationUseCase {
  const CreateConversationUseCase(this._repository);

  final ConversationRepository _repository;

  /// Execute the use case.
  Future<Conversation> call({
    String title = 'New Chat',
    String? modelId,
  }) async {
    return _repository.createConversation(title: title, modelId: modelId);
  }
}
