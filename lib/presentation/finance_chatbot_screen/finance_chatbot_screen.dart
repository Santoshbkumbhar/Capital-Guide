import 'package:flutter/material.dart';

import '../../services/chatbot_ai_service.dart';
import './widgets/message_bubble_widget.dart';
import './widgets/suggested_questions_widget.dart';
import './widgets/typing_indicator_widget.dart';

class FinanceChatbotScreen extends StatefulWidget {
  const FinanceChatbotScreen({super.key});

  @override
  State<FinanceChatbotScreen> createState() => _FinanceChatbotScreenState();
}

class _FinanceChatbotScreenState extends State<FinanceChatbotScreen> {
  final ChatbotAIService _chatbotService = ChatbotAIService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [];
  bool _isTyping = false;
  bool _isLoading = true;
  String? _userRiskProfile;

  final List<String> _suggestedQuestions = [
    'Best SIP options for me',
    'Market outlook today',
    'Tax saving investments',
    'Mutual fund recommendations',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() {
      _userRiskProfile = 'moderate';
      _isLoading = false;
    });
  }

  void _addWelcomeMessage() {
    _messages.add({
      'role': 'assistant',
      'content':
          'Namaste! 🙏 I’m your AI financial advisor. How can I help you with your investments today?',
      'timestamp': DateTime.now(),
    });
  }

  // ----------------------------------------------------------
  // FIXED: SIMPLE, NON-STREAMING DeepSeek message sending
  // ----------------------------------------------------------
  Future<void> _sendSimpleMessage(String message) async {
    if (message.trim().isEmpty) return;

    final userMessage = {
      'role': 'user',
      'content': message,
      'timestamp': DateTime.now(),
    };

    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
      _messageController.clear();
    });

    _scrollToBottom();

    try {
      final botResponse = await _chatbotService.sendMessage(
        userMessage: message,
        userId: null,
        userRiskProfile: _userRiskProfile,
      );

      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': botResponse,
          'timestamp': DateTime.now(),
        });
        _isTyping = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': 'Sorry, I encountered an error. Please try again.',
          'timestamp': DateTime.now(),
        });
        _isTyping = false;
      });
    }
  }
  // ----------------------------------------------------------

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.smart_toy, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Financial Advisor'),
                Text(
                  'Online',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.green,
                      ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _chatbotService.clearConversation();
                _messages.clear();
                _addWelcomeMessage();
              });
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_userRiskProfile != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      'Risk Profile: $_userRiskProfile',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length && _isTyping) {
                        return const TypingIndicatorWidget();
                      }

                      final message = _messages[index];
                      final isUser = message['role'] == 'user';

                      return MessageBubbleWidget(
                        message: message['content'],
                        isUser: isUser,
                        timestamp: message['timestamp'],
                        isStreaming: false, // no streaming used
                      );
                    },
                  ),
                ),
                if (_messages.length <= 2)
                  SuggestedQuestionsWidget(
                    questions: _suggestedQuestions,
                    onQuestionTap: _sendSimpleMessage,
                  ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(13),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Ask about investments…',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            maxLines: null,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _sendSimpleMessage,
                          ),
                        ),
                        const SizedBox(width: 8),
                        FloatingActionButton(
                          mini: true,
                          onPressed: _isTyping
                              ? null
                              : () =>
                                  _sendSimpleMessage(_messageController.text),
                          child: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
