import 'package:dio/dio.dart';

class MarketDataApiService {
  final Dio _dio;
  final String _apiKey;

  MarketDataApiService({Dio? dio, String? apiKey, String? baseUrl})
      : _apiKey = apiKey ?? const String.fromEnvironment('MARKET_API_KEY'),
        _dio = dio ??
            Dio(BaseOptions(baseUrl: baseUrl ?? 'https://api.twelvedata.com'));

  Future<Map<String, dynamic>> getMarketData(
      {required List<String> symbols}) async {
    if ((_apiKey).isEmpty) {
      final demo = {
        'indices': [
          {
            'name': 'NIFTY 50',
            'value': 23104.25,
            'changePercent': 0.42,
          },
          {
            'name': 'SENSEX',
            'value': 76582.18,
            'changePercent': 0.35,
          },
        ],
        'topGainers': [
          {
            'symbol': 'RELIANCE',
            'name': 'Reliance Industries Ltd',
            'price': 2450.50,
            'changePercent': 1.85,
            'volume': 14500000,
          },
          {
            'symbol': 'TCS',
            'name': 'Tata Consultancy Services',
            'price': 3585.20,
            'changePercent': 1.12,
            'volume': 8200000,
          },
          {
            'symbol': 'HDFCBANK',
            'name': 'HDFC Bank Ltd',
            'price': 1650.75,
            'changePercent': 0.98,
            'volume': 12100000,
          },
          {
            'symbol': 'BAJFINANCE',
            'name': 'Bajaj Finance Ltd',
            'price': 7150.80,
            'changePercent': 1.45,
            'volume': 3200000,
          },
          {
            'symbol': 'KOTAKBANK',
            'name': 'Kotak Mahindra Bank Ltd',
            'price': 1775.40,
            'changePercent': 0.76,
            'volume': 4100000,
          },
          {
            'symbol': 'LT',
            'name': 'Larsen & Toubro Ltd',
            'price': 3580.60,
            'changePercent': 0.68,
            'volume': 2900000,
          },
          {
            'symbol': 'AXISBANK',
            'name': 'Axis Bank Ltd',
            'price': 1215.10,
            'changePercent': 0.82,
            'volume': 9800000,
          },
          {
            'symbol': 'SUNPHARMA',
            'name': 'Sun Pharmaceutical Industries Ltd',
            'price': 1558.30,
            'changePercent': 0.73,
            'volume': 3600000,
          },
          {
            'symbol': 'TATASTEEL',
            'name': 'Tata Steel Ltd',
            'price': 125.40,
            'changePercent': 1.25,
            'volume': 26500000,
          },
          {
            'symbol': 'BHARTIARTL',
            'name': 'Bharti Airtel Ltd',
            'price': 1450.20,
            'changePercent': 0.55,
            'volume': 8400000,
          },
        ],
        'topLosers': [
          {
            'symbol': 'INFY',
            'name': 'Infosys Ltd',
            'price': 1498.40,
            'changePercent': -0.76,
            'volume': 9300000,
          },
          {
            'symbol': 'ITC',
            'name': 'ITC Ltd',
            'price': 456.30,
            'changePercent': -0.54,
            'volume': 7400000,
          },
          {
            'symbol': 'WIPRO',
            'name': 'Wipro Ltd',
            'price': 465.90,
            'changePercent': -0.62,
            'volume': 5200000,
          },
          {
            'symbol': 'COALINDIA',
            'name': 'Coal India Ltd',
            'price': 426.10,
            'changePercent': -0.38,
            'volume': 11000000,
          },
          {
            'symbol': 'HINDUNILVR',
            'name': 'Hindustan Unilever Ltd',
            'price': 2435.20,
            'changePercent': -0.47,
            'volume': 2600000,
          },
          {
            'symbol': 'ULTRACEMCO',
            'name': 'UltraTech Cement Ltd',
            'price': 11580.00,
            'changePercent': -0.33,
            'volume': 1500000,
          },
          {
            'symbol': 'MARUTI',
            'name': 'Maruti Suzuki India Ltd',
            'price': 11450.00,
            'changePercent': -0.29,
            'volume': 2100000,
          },
        ],
        'mostActive': [
          {
            'symbol': 'SBIN',
            'name': 'State Bank of India',
            'price': 612.45,
            'changePercent': 0.42,
            'volume': 18500000,
          },
          {
            'symbol': 'ICICIBANK',
            'name': 'ICICI Bank Ltd',
            'price': 980.10,
            'changePercent': 0.28,
            'volume': 16800000,
          },
          {
            'symbol': 'RELIANCE',
            'name': 'Reliance Industries Ltd',
            'price': 2450.50,
            'changePercent': 1.85,
            'volume': 14500000,
          },
          {
            'symbol': 'AXISBANK',
            'name': 'Axis Bank Ltd',
            'price': 1215.10,
            'changePercent': 0.82,
            'volume': 9800000,
          },
          {
            'symbol': 'TATASTEEL',
            'name': 'Tata Steel Ltd',
            'price': 125.40,
            'changePercent': 1.25,
            'volume': 26500000,
          },
          {
            'symbol': 'INFY',
            'name': 'Infosys Ltd',
            'price': 1498.40,
            'changePercent': -0.76,
            'volume': 9300000,
          },
          {
            'symbol': 'LT',
            'name': 'Larsen & Toubro Ltd',
            'price': 3580.60,
            'changePercent': 0.68,
            'volume': 2900000,
          },
          {
            'symbol': 'NTPC',
            'name': 'NTPC Ltd',
            'price': 329.80,
            'changePercent': 0.35,
            'volume': 14200000,
          },
        ],
        'sectorPerformance': [
          {
            'sector': 'Banking',
            'changePercent': 1.20,
            'topStock': 'HDFCBANK',
          },
          {
            'sector': 'IT',
            'changePercent': -0.80,
            'topStock': 'INFY',
          },
          {
            'sector': 'Pharma',
            'changePercent': 0.65,
            'topStock': 'SUNPHARMA',
          },
        ],
        'marketStatus': _computeMarketStatus(),
        'lastUpdated': DateTime.now().toIso8601String(),
      };
      return demo;
    }
    final resolved =
        symbols.map((s) => s.endsWith('.NSE') ? s : '$s.NSE').toList();
    final response = await _dio.get('/quote', queryParameters: {
      'symbol': resolved.join(','),
      'apikey': _apiKey,
    });

    final data = _normalizeQuoteResponse(response.data);
    final indices = await _getIndices();

    data['indices'] = indices;
    data['sectorPerformance'] = [];
    data['marketStatus'] = _computeMarketStatus();
    data['lastUpdated'] = DateTime.now().toIso8601String();

    return data;
  }

  Map<String, dynamic> _normalizeQuoteResponse(dynamic raw) {
    final items = <Map<String, dynamic>>[];
    if (raw is Map && raw['data'] is List) {
      for (final item in raw['data']) {
        items.add(_mapQuote(item));
      }
    } else if (raw is Map) {
      items.add(_mapQuote(raw));
    }

    final gainers = items
        .where((m) => (m['changePercent'] ?? 0).toDouble() > 0)
        .toList()
      ..sort((a, b) =>
          (b['changePercent'] ?? 0).compareTo(a['changePercent'] ?? 0));
    final losers = items
        .where((m) => (m['changePercent'] ?? 0).toDouble() < 0)
        .toList()
      ..sort((a, b) =>
          (a['changePercent'] ?? 0).compareTo(b['changePercent'] ?? 0));
    final active = List<Map<String, dynamic>>.from(items)
      ..sort((a, b) => (b['volume'] ?? 0).compareTo(a['volume'] ?? 0));

    return {
      'topGainers': gainers.take(6).toList(),
      'topLosers': losers.take(6).toList(),
      'mostActive': active.take(6).toList(),
    };
  }

  Map<String, dynamic> _mapQuote(dynamic item) {
    final m = item as Map;
    final symbol = (m['symbol'] ?? '').toString();
    return {
      'symbol': symbol.replaceAll('.NSE', ''),
      'name': (m['name'] ?? symbol).toString(),
      'price': _toDouble(m['price']),
      'changePercent': _toDouble(m['percent_change']),
      'volume': _toInt(m['volume']),
    };
  }

  Future<List<Map<String, dynamic>>> _getIndices() async {
    try {
      final resp = await _dio.get('/quote', queryParameters: {
        'symbol': 'NSEI,BSESN',
        'apikey': _apiKey,
      });
      final list = <Map<String, dynamic>>[];
      if (resp.data is Map && resp.data['data'] is List) {
        for (final item in resp.data['data']) {
          final m = item as Map;
          final name =
              (m['symbol'] ?? '').toString() == 'NSEI' ? 'NIFTY 50' : 'SENSEX';
          list.add({
            'name': name,
            'value': _toDouble(m['price']),
            'changePercent': _toDouble(m['percent_change']),
          });
        }
      } else if (resp.data is Map) {
        final m = resp.data as Map;
        list.add({
          'name': 'NIFTY 50',
          'value': _toDouble(m['price']),
          'changePercent': _toDouble(m['percent_change']),
        });
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  String _computeMarketStatus() {
    final now = DateTime.now().toUtc();
    return now.weekday >= 1 && now.weekday <= 5 ? 'Open' : 'Closed';
  }

  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }
}
