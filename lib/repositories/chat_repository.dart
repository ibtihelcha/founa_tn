
abstract class ChatRepository {
  Stream<String> sendMessageStream(String message);

  void newConversation();
}
