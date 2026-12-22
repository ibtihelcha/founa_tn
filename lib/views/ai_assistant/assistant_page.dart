
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/chat_viewmodel.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final TextEditingController _messageController =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  ChatViewModel? _viewModel;

  String? _initializationError;

  final List<String> _suggestions = [
    'J’ai des œufs et des tomates, que préparer ?',
    'Donne-moi une recette de couscous tunisien.',
    'Je veux un repas tunisien économique.',
    'Comment préparer une ojja merguez ?',
  ];

  @override
  void initState() {
    super.initState();

    try {
      _viewModel = ChatViewModel();
    } catch (e) {
      _initializationError = e.toString();
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _viewModel?.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? suggestion]) async {
    final message =
        (suggestion ?? _messageController.text).trim();

    if (message.isEmpty || _viewModel == null) return;

    if (_viewModel!.isLoading) return;

    _messageController.clear();

    _scrollToBottom();

    await _viewModel!.sendMessage(message);

    if (!mounted) return;

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _newConversation() {
    if (_viewModel == null || _viewModel!.isLoading) {
      return;
    }

    _viewModel!.newConversation();

    _messageController.clear();

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    if (_initializationError != null || _viewModel == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.key_off,
                color: AppTheme.primary,
                size: 55,
              ),
              const SizedBox(height: 15),
              const Text(
                'Configuration Gemini nécessaire',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.text,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _initializationError ?? 'Impossible de démarrer Founa AI.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _viewModel!,
      builder: (context, child) {
        final messages = _viewModel!.messages;
        final isLoading = _viewModel!.isLoading;

        return Column(
          children: [
            // En-tête de l'assistant.
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              color: Colors.white,
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFF5E6EA),
                    child: Icon(
                      Icons.smart_toy,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Founa AI',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: AppTheme.text,
                          ),
                        ),
                        Text(
                          'Ton chef tunisien intelligent 🍲',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Nouvelle conversation',
                    onPressed: isLoading ? null : _newConversation,
                    icon: const Icon(
                      Icons.add_comment_outlined,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),

            // Liste des messages.
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length + (isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == messages.length) {
                    return _buildTypingIndicator();
                  }

                  final message = messages[index];

                  return _buildMessage(
                    message.text,
                    message.isUser,
                    isError: message.isError,
                  );
                },
              ),
            ),

            // Suggestions au début de la conversation.
            if (messages.length == 1 && !isLoading)
              Container(
                height: 105,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _suggestions.map((suggestion) {
                    return Padding(
                      padding: const EdgeInsets.all(5),
                      child: ActionChip(
                        label: Text(
                          suggestion,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: const Color(0xFFF5E6EA),
                        side: BorderSide.none,
                        onPressed: () => _sendMessage(suggestion),
                      ),
                    );
                  }).toList(),
                ),
              ),

            // Zone de saisie.
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 15),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Écris ton message...',
                        filled: true,
                        fillColor: const Color(0xFFFFF8F0),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppTheme.primary,
                    child: IconButton(
                      onPressed: isLoading
                          ? null
                          : () => _sendMessage(),
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMessage(
    String text,
    bool isUser, {
    bool isError = false,
  }) {
    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.symmetric(vertical: 7),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser
              ? AppTheme.primary
              : isError
                  ? const Color(0xFFFFEEEE)
                  : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser
                ? Colors.white
                : isError
                    ? Colors.red
                    : AppTheme.text,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.primary,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Founa AI réfléchit...',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
