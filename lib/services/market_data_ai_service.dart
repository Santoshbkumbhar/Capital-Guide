import 'dart:convert';

import './openai_client.dart';
import './openai_service.dart';

class MarketDataAIService {
  final OpenAIClient _client;

  MarketDataAIService() : _client = OpenAIClient(OpenAIService().dio);

  Future<Map<String, dynamic>> getMarketAnalysis({
    required String marketType,
    required String timeframe,
  }) async {
    try {
      final prompt = '''
You are a real-time Indian stock market analyst. Provide comprehensive market analysis for $marketType with $timeframe timeframe.

Generate market data in the following JSON format:
{
  "indices": [
    {
      "name": "Index Name (NIFTY50/Sensex/Bank NIFTY)",
      "value": current_value,
      "change": change_points,
      "changePercent": change_percentage
    }
  ],
  "topGainers": [
    {
      "symbol": "Stock Symbol",
      "name": "Company Name",
      "price": current_price,
      "change": change_amount,
      "changePercent": change_percentage,
      "volume": trading_volume
    }
  ],
  "topLosers": [
    {
      "symbol": "Stock Symbol",
      "name": "Company Name",
      "price": current_price,
      "change": change_amount,
      "changePercent": change_percentage,
      "volume": trading_volume
    }
  ],
  "mostActive": [
    {
      "symbol": "Stock Symbol",
      "name": "Company Name",
      "price": current_price,
      "change": change_amount,
      "changePercent": change_percentage,
      "volume": trading_volume
    }
  ],
  "sectorPerformance": [
    {
      "sector": "Sector Name (Banking/IT/Pharma/Auto)",
      "changePercent": sector_change_percentage,
      "topStock": "Leading stock in sector"
    }
  ],
  "marketStatus": "Open/Closed",
  "lastUpdated": "ISO timestamp"
}

Focus on real NSE/BSE listed companies with realistic price movements. Provide 5-6 stocks in each category.
''';

      final messages = [
        Message(
          role: 'system',
          content:
              'You are an Indian stock market analyst providing real-time market data and analysis.',
        ),
        Message(role: 'user', content: prompt),
      ];

      final response = await _client.createChatCompletion(
        messages: messages,
        model: 'gpt-5-mini',
        reasoningEffort: 'medium',
        options: {'max_completion_tokens': 3000},
      );

      final jsonText = _extractJsonFromResponse(response.text);
      final result = jsonDecode(jsonText) as Map<String, dynamic>;

      return result;
    } catch (e) {
      throw Exception('Failed to fetch market analysis: $e');
    }
  }

  Future<Map<String, dynamic>> getStockDetails({
    required String symbol,
  }) async {
    try {
      final prompt = '''
You are a stock market analyst. Provide detailed analysis for Indian stock with symbol: $symbol

Generate analysis in the following JSON format:
{
  "symbol": "$symbol",
  "name": "Full Company Name",
  "price": current_price,
  "change": change_amount,
  "changePercent": change_percentage,
  "dayHigh": day_high_price,
  "dayLow": day_low_price,
  "volume": trading_volume,
  "marketCap": market_capitalization,
  "pe": price_to_earnings_ratio,
  "analysis": "Brief fundamental analysis",
  "recommendation": "Buy/Hold/Sell",
  "targetPrice": analyst_target_price,
  "riskLevel": "Low/Medium/High"
}

Provide realistic data for NSE/BSE listed company.
''';

      final messages = [
        Message(role: 'user', content: prompt),
      ];

      final response = await _client.createChatCompletion(
        messages: messages,
        model: 'gpt-5-mini',
        reasoningEffort: 'medium',
      );

      final jsonText = _extractJsonFromResponse(response.text);
      final result = jsonDecode(jsonText) as Map<String, dynamic>;

      return result;
    } catch (e) {
      throw Exception('Failed to fetch stock details: $e');
    }
  }

  Stream<String> streamMarketUpdates({
    required List<String> symbols,
  }) async* {
    final prompt = '''
Provide real-time market update stream for Indian stocks: ${symbols.join(', ')}

Stream format: "SYMBOL: PRICE (CHANGE%)" one per line. Update every line with latest data.
''';

    final messages = [
      Message(role: 'user', content: prompt),
    ];

    await for (final content in _client.streamContentOnly(
      messages: messages,
      model: 'gpt-5-mini',
    )) {
      yield content;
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
