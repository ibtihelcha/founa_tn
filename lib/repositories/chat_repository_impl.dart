
import '../services/gemini_service.dart';
import 'chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final GeminiService _geminiService;

  ChatRepositoryImpl({
    GeminiService? geminiService,
  }) : _geminiService = geminiService ?? GeminiService();

  @override
  Stream<String> sendMessageStream(String message) {
    return _geminiService.sendMessageStream(message);
  }

  @override
  void newConversation() {
    _geminiService.newConversation();
  }
}
