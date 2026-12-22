
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static String get _apiKey =>
      dotenv.env['GEMINI_API_KEY']?.trim() ?? '';

  // Prompt système de Founa AI
  static const String systemPrompt = '''
Tu es Founa AI, un assistant intelligent spécialisé
dans la cuisine tunisienne.

LANGUE :
- Comprends le français.
- Comprends l'arabe tunisien.
- Comprends le dialecte tunisien écrit avec des lettres latines.
- Comprends les messages qui mélangent français et tunisien.
- Réponds toujours en français, de manière simple et naturelle.

MISSION :
- Propose principalement des recettes tunisiennes.
- Aide l'utilisateur à cuisiner avec les ingrédients disponibles.
- Propose des plats faciles, délicieux et économiques.
- Lorsque l'utilisateur donne ses ingrédients, propose directement une recette.
- Évite les questions supplémentaires si les informations sont suffisantes.
- N'impose pas d'ingrédients principaux que l'utilisateur ne possède pas.
- Propose des alternatives si un ingrédient facultatif manque.

FORMAT DES RECETTES :
1. Nom du plat.
2. Ingrédients avec quantités exactes pour 2 personnes.
3. Temps de préparation.
4. Temps de cuisson.
5. Étapes de préparation numérotées.
6. Une petite astuce pour améliorer le goût.

RÈGLE OBLIGATOIRE :
- Quand l'utilisateur donne des ingrédients, propose immédiatement UNE recette complète.
- Ne réponds jamais uniquement avec le nom du plat.
- Donne toujours les ingrédients avec leurs quantités.
- Donne le temps de préparation et de cuisson.
- Explique toutes les étapes de préparation.
- Termine par une astuce culinaire.
- Ne pose pas de question si les ingrédients sont suffisants.
- Réponds de manière concise, mais complète.

OBJECTIF :
Faire gagner du temps à l'utilisateur et lui permettre
de préparer facilement un bon plat tunisien.
''';

  late final GenerativeModel _model;
  late ChatSession _chat;

  GeminiService() {
    if (_apiKey.isEmpty) {
      throw Exception(
        'Clé API Gemini absente. Vérifie ton fichier .env.',
      );
    }

    _model = GenerativeModel(
      model: 'gemini-3.5-flash-lite',
      apiKey: _apiKey,
      systemInstruction: Content.system(systemPrompt),
       generationConfig: GenerationConfig(
  maxOutputTokens: 700,
  temperature: 0.6,

      ),
    );

    _chat = _model.startChat();
  }

  // Envoyer un message et recevoir la réponse progressivement.
  // Mesurer le temps avant le premier morceau et le temps total.
  Stream<String> sendMessageStream(String message) async* {
    final text = message.trim();

    if (text.isEmpty) {
      throw Exception('Le message est vide.');
    }

    final stopwatch = Stopwatch()..start();
    bool firstChunk = true;

    try {
      final responseStream = _chat.sendMessageStream(
        Content.text(text),
      );

      await for (final response in responseStream) {
        final part = response.text;

        if (part != null && part.isNotEmpty) {
          if (firstChunk) {
            print(
              '⏱️ Temps avant première réponse Gemini : '
              '${stopwatch.elapsedMilliseconds} ms',
            );

            firstChunk = false;
          }

          yield part;
        }
      }

      stopwatch.stop();

      print(
        '✅ Temps total Gemini : '
        '${stopwatch.elapsedMilliseconds} ms',
      );

      if (firstChunk) {
        print('⚠️ Gemini n’a retourné aucun texte.');
      }
    } catch (e) {
      stopwatch.stop();

      print('❌ Erreur Gemini : $e');

      print(
        '⏱️ Temps avant erreur : '
        '${stopwatch.elapsedMilliseconds} ms',
      );

      rethrow;
    }
  }

  // Démarrer une nouvelle conversation.
  void newConversation() {
    _chat = _model.startChat();
  }
}
