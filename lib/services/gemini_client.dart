import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiClient {
  static final GeminiClient _instance = GeminiClient._internal();
  factory GeminiClient() => _instance;

  GenerativeModel? _model;

  static const String _envApiKey = String.fromEnvironment("GEMINI_API_KEY");

  GeminiClient._internal() {
    if (_envApiKey.isNotEmpty) {
      initialize(apiKey: _envApiKey);
    }
  }

  void initialize({
    required String apiKey,
    String modelName = "gemini-1.5-flash",
  }) {
    _model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
    );
  }

  bool get isInitialized => _model != null;

  Future<String> generateContent({
    required List<String> messages,
    double temperature = 0.7,
    int maxOutputTokens = 1024,
  }) async {
    if (!isInitialized) {
      throw Exception("Gemini client is not initialized.");
    }

    if (messages.isEmpty) {
      throw Exception("Messages cannot be empty.");
    }

    try {
      // New correct format for Gemini
      final contents = messages.map((msg) => Content.text(msg)).toList();

      final response = await _model!.generateContent(
        contents,
        generationConfig: GenerationConfig(
          temperature: temperature,
          maxOutputTokens: maxOutputTokens,
        ),
      );

      return response.text?.trim() ?? "(No response)";
    } catch (e) {
      throw Exception("Gemini request failed: $e");
    }
  }
}
