/// Message status enumeration.
///
/// Represents the current state of a message.
enum MessageStatus {
  /// Message is being sent
  sending,

  /// Message has been sent successfully
  sent,

  /// AI is generating a response
  generating,

  /// Message/response is complete
  complete,

  /// Message failed to send or generate
  error,
}

/// Extension methods for [MessageStatus].
extension MessageStatusExtension on MessageStatus {
  /// Whether the message is in a loading state.
  bool get isLoading =>
      this == MessageStatus.sending || this == MessageStatus.generating;

  /// Whether the message has completed successfully.
  bool get isComplete =>
      this == MessageStatus.complete || this == MessageStatus.sent;

  /// Whether the message has an error.
  bool get hasError => this == MessageStatus.error;

  /// Display name for the status.
  String get displayName {
    switch (this) {
      case MessageStatus.sending:
        return 'Sending';
      case MessageStatus.sent:
        return 'Sent';
      case MessageStatus.generating:
        return 'Generating';
      case MessageStatus.complete:
        return 'Complete';
      case MessageStatus.error:
        return 'Error';
    }
  }
}
