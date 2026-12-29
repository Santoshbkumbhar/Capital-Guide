// gemini_chat_service.dart
// A higher-level chat service that keeps a minimal history and uses GeminiClient.
// Keeps history as strings (system, user, assistant) and trims to avoid hitting token limits.

import 'gemini_client.dart';

class GeminiChatService {
  final GeminiClient _client = GeminiClient();

  // Minimal history stored as plain strings. Format: "role: content"
  // First item should ideally be a system prompt.
  final List<Map<String, String>> _history = [];

  // Configure limit of messages kept to avoid huge context
  final int _maxHistoryMessages = 20;

  /// Optional: call this at app startup if you have an API key (runtime init)
  void initialize(
      {required String apiKey, String modelName = 'gemini-1.5-flash'}) {
    _client.initialize(apiKey: apiKey, modelName: modelName);
  }

  void clearHistory() {
    _history.clear();
  }

  List<Map<String, String>> getHistory() => List.unmodifiable(_history);

  void _addToHistory(String role, String content) {
    _history.add({'role': role, 'content': content});
    if (_history.length > _maxHistoryMessages) {
      // keep first system prompt if present, otherwise trim from the start
      // ensure at least the latest messages are kept
      final keep = <Map<String, String>>[];
      if (_history.isNotEmpty && _history.first['role'] == 'system') {
        keep.add(_history.first);
      }
      keep.addAll(_history
          .sublist(_history.length - (_maxHistoryMessages - keep.length)));
      _history
        ..clear()
        ..addAll(keep);
    }
  }

  /// Sends a user message and returns the assistant's reply.
  /// Throws Exception on fatal errors (e.g., client not initialized).
  Future<String> sendMessage({
    required String userMessage,
    String? userId,
    String? userRiskProfile,
    double temperature = 0.7,
  }) async {
    if (userMessage.trim().isEmpty) {
      throw ArgumentError.value(
          userMessage, 'userMessage', 'Message cannot be empty');
    }

    // Ensure client is initialized
    if (!_client.isInitialized) {
      throw StateError(
          'Gemini client not initialized. Call initialize() first.');
    }

    // Build a system prompt including optional user context
    final systemPrompt = StringBuffer()
      ..writeln(
          'You are a SEBI-compliant financial advisor chatbot for Indian investors.')
      ..writeln('Provide clear, safe, and regulation-aware financial guidance.')
      ..writeln(
          'Explain concepts simply with optional Hindi translations when helpful.')
      ..writeln(
          'Always include risk disclaimers for market-linked investments.')
      ..writeln()
      ..writeln(userId != null ? 'User ID: $userId' : '')
      ..writeln(
          userRiskProfile != null ? 'Risk Profile: $userRiskProfile' : '');

    // Add system prompt to history if it's not already the first message
    if (_history.isEmpty || _history.first['role'] != 'system') {
      _addToHistory('system', systemPrompt.toString());
    } else {
      // update system prompt (keep as first)
      _history[0] = {'role': 'system', 'content': systemPrompt.toString()};
    }

    // Save user message
    _addToHistory('user', userMessage);

    // Build messages array for the client in order: system + history
    final messagesToSend =
        _history.map((m) => '${m['role']}: ${m['content']}').toList();

    try {
      final reply = await _client.generateContent(
        messages: messagesToSend,
        temperature: temperature,
      );

      final assistantText = reply.trim();

      // Add assistant response to history
      _addToHistory('assistant', assistantText);

      return assistantText;
    } catch (e) {
      print('GeminiChatService.sendMessage error: $e');
      // rethrow so caller can show fallback; or return fallback if you prefer:
      throw Exception('AI service not available: $e');
    }
  }
}
