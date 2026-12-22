
import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../repositories/chat_repository.dart';
import '../repositories/chat_repository_impl.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository _repository;

  ChatViewModel({
    ChatRepository? repository,
  }) : _repository = repository ?? ChatRepositoryImpl() {
    _addWelcomeMessage();
  }

  final List<ChatMessage> _messages = [];

  List<ChatMessage> get messages =>
      List.unmodifiable(_messages);

  bool isLoading = false;
  String? errorMessage;

  // Message de bienvenue
  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage.assistant(
        'Ahlan bik ! 👋 Je suis Founa AI, ton assistant '
        'culinaire tunisien. 🍲\n\n'
        'Dis-moi quels ingrédients tu as dans ta cuisine '
        'ou quelle recette tu souhaites préparer !',
      ),
    );
  }

  // Envoyer un message et recevoir la réponse progressivement
  Future<void> sendMessage(String message) async {
    final text = message.trim();

    if (text.isEmpty || isLoading) return;

    // Ajouter le message utilisateur
    _messages.add(ChatMessage.user(text));

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    // Ajouter une bulle vide pour la réponse IA
    final assistantIndex = _messages.length;

    _messages.add(
      ChatMessage.assistant(''),
    );

    notifyListeners();

    final answerBuffer = StringBuffer();

    try {
      // Réception progressive de la réponse Gemini
      await for (final part
          in _repository.sendMessageStream(text)) {
        if (part.isEmpty) continue;

        answerBuffer.write(part);

        // Actualiser la bulle de réponse
        _messages[assistantIndex] =
            ChatMessage.assistant(
          answerBuffer.toString(),
        );

        notifyListeners();
      }

      // Vérifier si Gemini a retourné une réponse
      if (answerBuffer.isEmpty) {
        throw Exception(
          'Gemini a retourné une réponse vide.',
        );
      }
    } catch (e) {
      errorMessage = e.toString();

      final errorText = answerBuffer.isEmpty
          ? 'Désolée, une erreur est survenue.\n\n'
              'Vérifie ta connexion Internet et ta clé API.\n\n'
              'Détail : $e'
          : '${answerBuffer.toString()}\n\n'
              'La réponse a été interrompue : $e';

      _messages[assistantIndex] =
          ChatMessage.assistant(
        errorText,
        isError: true,
      );

      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Commencer une nouvelle conversation
  void newConversation() {
    if (isLoading) return;

    _repository.newConversation();

    _messages.clear();

    _addWelcomeMessage();

    errorMessage = null;
    notifyListeners();
  }
}
