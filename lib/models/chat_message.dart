
class ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;
  final DateTime createdAt;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
    required this.createdAt,
  });

  factory ChatMessage.user(String text) {
    return ChatMessage(
      text: text,
      isUser: true,
      createdAt: DateTime.now(),
    );
  }

  factory ChatMessage.assistant(
    String text, {
    bool isError = false,
  }) {
    return ChatMessage(
      text: text,
      isUser: false,
      isError: isError,
      createdAt: DateTime.now(),
    );
  }
}
