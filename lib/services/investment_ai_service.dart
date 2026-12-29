import 'dart:convert';

import './openai_client.dart';
import './openai_service.dart';

class InvestmentAIService {
  final OpenAIClient _client;

  InvestmentAIService() : _client = OpenAIClient(OpenAIService().dio);

  Future<Map<String, dynamic>> generateInvestmentRecommendations({
    required String riskProfile,
    required double monthlySipAmount,
    required int age,
    required double monthlyIncome,
    required int investmentHorizon,
  }) async {
    try {
      final prompt = '''
You are a SEBI-compliant financial advisor for Indian investors. Generate personalized investment recommendations based on the following user profile:

Risk Profile: $riskProfile
Monthly SIP Amount: ₹${monthlySipAmount.toStringAsFixed(0)}
Age: $age years
Monthly Income: ₹${monthlyIncome.toStringAsFixed(0)}
Investment Horizon: $investmentHorizon years

Provide recommendations in the following JSON format:
{
  "allocations": [
    {
      "type": "Investment Category Name",
      "percentage": percentage_value
    }
  ],
  "recommendations": [
    {
      "name": "Specific Investment Product Name",
      "type": "Category (Equity/Mutual Funds/Government Scheme/Commodity/Debt)",
      "percentage": allocation_percentage,
      "expectedReturns": expected_annual_returns,
      "risk": "Low/Medium/High",
      "explanation": "Detailed explanation for Indian context",
      "tip": "Actionable investment tip"
    }
  ]
}

Focus on Indian financial instruments: NIFTY50, Sensex stocks, Indian mutual funds, PPF, NPS, Sukanya Samriddhi, MCX Gold, and Indian liquid/debt funds. Ensure allocations sum to 100%.
''';

      final messages = [
        Message(
            role: 'system',
            content:
                'You are a SEBI-compliant financial advisor specializing in Indian investments.'),
        Message(role: 'user', content: prompt),
      ];

      final response = await _client.createChatCompletion(
        messages: messages,
        model: 'gpt-5-mini',
        reasoningEffort: 'medium',
        options: {'max_completion_tokens': 2000},
      );

      final jsonText = _extractJsonFromResponse(response.text);
      final result = jsonDecode(jsonText) as Map<String, dynamic>;

      return result;
    } catch (e) {
      throw Exception('Failed to generate recommendations: $e');
    }
  }

  Future<String> explainInvestmentInHindi({
    required String investmentName,
    required String explanation,
  }) async {
    try {
      final prompt = '''
Translate the following investment explanation to Hindi (Devanagari script), maintaining financial terminology accuracy:

Investment: $investmentName
Explanation: $explanation

Provide only the Hindi translation, no additional text.
''';

      final messages = [
        Message(role: 'user', content: prompt),
      ];

      final response = await _client.createChatCompletion(
        messages: messages,
        model: 'gpt-5-mini',
        reasoningEffort: 'minimal',
      );

      return response.text.trim();
    } catch (e) {
      return explanation; // Fallback to English if translation fails
    }
  }

  String _extractJsonFromResponse(String responseText) {
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(responseText);
    if (jsonMatch != null) {
      return jsonMatch.group(0)!;
    }

    final cleanedText =
        responseText.replaceAll('```json', '').replaceAll('```', '').trim();

    return cleanedText;
  }
}
