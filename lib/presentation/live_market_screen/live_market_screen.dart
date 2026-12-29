import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/market_indices_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/sector_performance_widget.dart';
import './widgets/stock_list_widget.dart';

class LiveMarketScreen extends StatefulWidget {
  const LiveMarketScreen({Key? key}) : super(key: key);

  @override
  State<LiveMarketScreen> createState() => _LiveMarketScreenState();
}

class _LiveMarketScreenState extends State<LiveMarketScreen> {
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  Map<String, dynamic>? _marketData;
  String _selectedTab = 'All';
  final Map<String, dynamic> _sampleMarketData = {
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
  };

  @override
  void initState() {
    super.initState();
    _loadMarketData();
  }

  Future<void> _loadMarketData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final data = _sampleMarketData;
      if (mounted) {
        setState(() {
          _marketData = _normalizeMarketData(data);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _marketData = _normalizeMarketData(_sampleMarketData);
          _hasError = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: null, // Remove back button for onboarding flow
        automaticallyImplyLeading: false,
        title: Text(
          'Live Market',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Skip to dashboard
              Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
            },
            child: Text(
              'Skip',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadMarketData,
          child: _isLoading
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Loading market data...',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                )
              : _hasError
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'error_outline',
                            color: AppTheme.lightTheme.colorScheme.error,
                            size: 15.w,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            _errorMessage,
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.error,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          ElevatedButton(
                            onPressed: _loadMarketData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppTheme.lightTheme.colorScheme.primary,
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 1.5.h,
                              ),
                            ),
                            child: Text(
                              'Retry',
                              style: AppTheme.lightTheme.textTheme.bodyLarge
                                  ?.copyWith(
                                color:
                                    AppTheme.lightTheme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        // App Bar
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Live Market',
                                            style: AppTheme.lightTheme.textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.lightTheme
                                                  .colorScheme.onSurface,
                                            ),
                                          ),
                                          SizedBox(height: 0.5.h),
                                          Row(
                                            children: [
                                              Container(
                                                width: 2.w,
                                                height: 2.w,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.green,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.green
                                                          .withValues(
                                                              alpha: 0.4),
                                                      blurRadius: 6,
                                                      spreadRadius: 2,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(width: 2.w),
                                              Text(
                                                'Market is Open',
                                                style: AppTheme.lightTheme
                                                    .textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _loadMarketData,
                                      icon: Icon(
                                        Icons.refresh,
                                        color: AppTheme
                                            .lightTheme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 3.h),

                                // Search Bar
                                SearchBarWidget(
                                  onSearch: (query) {
                                    // Implement search functionality
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Market Indices
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 2.h,
                            ),
                            child: MarketIndicesWidget(
                              indices: (_marketData ??
                                      _sampleMarketData)['indices'] ??
                                  [],
                            ),
                          ),
                        ),

                        // Category Tabs
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: ['All', 'Gainers', 'Losers', 'Active']
                                    .map(
                                      (tab) => Padding(
                                        padding: EdgeInsets.only(right: 2.w),
                                        child: FilterChip(
                                          label: Text(tab),
                                          selected: _selectedTab == tab,
                                          onSelected: (selected) {
                                            setState(() {
                                              _selectedTab = tab;
                                            });
                                          },
                                          labelStyle: TextStyle(
                                            color: _selectedTab == tab
                                                ? AppTheme.lightTheme
                                                    .colorScheme.onPrimary
                                                : AppTheme.lightTheme
                                                    .colorScheme.onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          backgroundColor: AppTheme
                                              .lightTheme.colorScheme.surface,
                                          selectedColor: AppTheme
                                              .lightTheme.colorScheme.primary,
                                          checkmarkColor: AppTheme
                                              .lightTheme.colorScheme.onPrimary,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4.w,
                                            vertical: 1.h,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ),
                        ),

                        // Stock List
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: StockListWidget(
                              stocks: _getStocksForTab(),
                              onStockTap: (stock) {
                                // Handle stock tap
                              },
                            ),
                          ),
                        ),

                        // Sector Performance
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sector Performance',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme
                                        .lightTheme.colorScheme.onSurface,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                SectorPerformanceWidget(
                                  sectors: (_marketData ?? _sampleMarketData)[
                                          'sectorPerformance'] ??
                                      [],
                                ),
                              ],
                            ),
                          ),
                        ),

                        SliverToBoxAdapter(child: SizedBox(height: 8.h)),
                      ],
                    ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () {
              // Navigate to Dashboard as final step in onboarding
              Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.primary,
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Go to Dashboard',
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 2.w),
                CustomIconWidget(
                  iconName: 'dashboard',
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<dynamic> _getStocksForTab() {
    final data = _marketData ?? _sampleMarketData;
    if (_selectedTab == 'Gainers') {
      return (data['topGainers'] as List<dynamic>? ?? []);
    }
    if (_selectedTab == 'Losers') {
      return (data['topLosers'] as List<dynamic>? ?? []);
    }
    if (_selectedTab == 'Active') {
      return (data['mostActive'] as List<dynamic>? ?? []);
    }
    final gainers = (data['topGainers'] as List<dynamic>? ?? []);
    final losers = (data['topLosers'] as List<dynamic>? ?? []);
    final active = (data['mostActive'] as List<dynamic>? ?? []);
    final all = <Map<String, dynamic>>[];
    final seen = <String>{};
    for (final s in [...gainers, ...losers, ...active]) {
      if (s is Map) {
        final m = Map<String, dynamic>.from(s);
        final sym = (m['symbol'] ?? '').toString();
        if (sym.isEmpty) continue;
        if (seen.add(sym)) {
          all.add(m);
        }
      }
    }
    return all;
  }

  Map<String, dynamic> _normalizeMarketData(Map<String, dynamic> raw) {
    final indices = (raw['indices'] as List?) ?? [];
    final gainers = (raw['topGainers'] as List?) ?? [];
    final losers = (raw['topLosers'] as List?) ?? [];
    final active = (raw['mostActive'] as List?) ?? [];
    final sectors = (raw['sectorPerformance'] as List?) ?? [];

    List<Map<String, dynamic>> _normStocks(List list) {
      return list
          .whereType<Map>()
          .map((m) => {
                'symbol': (m['symbol'] ?? '').toString(),
                'name': (m['name'] ?? (m['symbol'] ?? '')).toString(),
                'price': _toDouble(m['price']) ?? 0.0,
                'changePercent': _toDouble(m['changePercent']) ?? 0.0,
                'volume': _toInt(m['volume']) ?? 0,
              })
          .toList();
    }

    List<Map<String, dynamic>> _normIndices(List list) {
      return list
          .whereType<Map>()
          .map((m) => {
                'name': (m['name'] ?? '').toString(),
                'value': _toDouble(m['value']) ?? 0.0,
                'changePercent': _toDouble(m['changePercent']) ?? 0.0,
              })
          .toList();
    }

    List<Map<String, dynamic>> _normSectors(List list) {
      return list
          .whereType<Map>()
          .map((m) => {
                'sector': (m['sector'] ?? '').toString(),
                'changePercent': _toDouble(m['changePercent']) ?? 0.0,
                'topStock': (m['topStock'] ?? 'N/A').toString(),
              })
          .toList();
    }

    return {
      'indices': _normIndices(indices),
      'topGainers': _normStocks(gainers),
      'topLosers': _normStocks(losers),
      'mostActive': _normStocks(active),
      'sectorPerformance': _normSectors(sectors),
      'marketStatus': (raw['marketStatus'] ?? 'Open').toString(),
      'lastUpdated':
          (raw['lastUpdated'] ?? DateTime.now().toIso8601String()).toString(),
    };
  }

  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }
}
