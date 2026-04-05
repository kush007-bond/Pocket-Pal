import 'package:pocket_pal/domain/entities/message.dart';
import 'package:pocket_pal/domain/entities/screen_capture.dart';
import 'package:pocket_pal/domain/enums/message_role.dart';
import 'package:pocket_pal/domain/enums/message_status.dart';
import 'package:pocket_pal/domain/repositories/conversation_repository.dart';
import 'package:uuid/uuid.dart';

/// Use case for sending a message in a conversation.
class SendMessageUseCase {
  const SendMessageUseCase(this._repository);

  final ConversationRepository _repository;

  /// Execute the use case.
  ///
  /// Creates a user message and adds it to the conversation.
  Future<Message> call({
    required String conversationId,
    required String content,
    ScreenCapture? screenContext,
  }) async {
    final message = Message(
      id: const Uuid().v4(),
      conversationId: conversationId,
      role: MessageRole.user,
      content: content,
      timestamp: DateTime.now(),
      screenContext: screenContext,
      status: MessageStatus.sent,
    );

    return _repository.addMessage(
      conversationId: conversationId,
      message: message,
    );
  }
}
