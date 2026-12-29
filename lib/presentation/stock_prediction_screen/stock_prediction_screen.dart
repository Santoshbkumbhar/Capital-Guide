import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/market_data_ai_service.dart';

import './widgets/prediction_chart_widget.dart';
import './widgets/prediction_summary_widget.dart';
import './widgets/stock_price_header_widget.dart';
import './widgets/stock_search_widget.dart';
import './widgets/technical_indicators_widget.dart';
import './widgets/watchlist_widget.dart';

class StockPredictionScreen extends StatefulWidget {
  const StockPredictionScreen({Key? key}) : super(key: key);

  @override
  State<StockPredictionScreen> createState() => _StockPredictionScreenState();
}

class _StockPredictionScreenState extends State<StockPredictionScreen>
    with SingleTickerProviderStateMixin {
  // Use your AI market service
  final MarketDataAIService _marketDataService = MarketDataAIService();

  late TabController _tabController;
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  Map<String, dynamic>? _predictionData;
  String _selectedStock = 'RELIANCE';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPredictionData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// 👉 Now this uses MarketDataAIService.getStockDetails()
  Future<void> _loadPredictionData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });

    try {
      // 1) Call your AI / market service
      final stockDetails = await _marketDataService.getStockDetails(
        symbol: _selectedStock,
      );

      // 2) Map response to the structure your UI expects
      final mappedData = {
        'stock': {
          'symbol': stockDetails['symbol'],
          'currentPrice': (stockDetails['price'] as num?)?.toDouble() ?? 0.0,
          'changePercentage':
              (stockDetails['changePercent'] as num?)?.toDouble() ?? 0.0,
          // You can make this smarter later (e.g. based on recommendation/risk)
          'confidence': 80.0,
        },
        'prediction': {
          'predictedPrice': (stockDetails['targetPrice'] as num?)?.toDouble() ??
              (stockDetails['price'] as num?)?.toDouble() ??
              0.0,
          'confidence': 80.0,
        },
        'analysis':
            stockDetails['analysis'] ?? 'No analysis available for this stock.',
        'risks': 'Risk level: ${stockDetails['riskLevel'] ?? 'Unknown'}',
        // Keep the raw data in case you need more fields in child widgets
        'raw': stockDetails,
      };

      if (!mounted) return;

      setState(() {
        _predictionData = mappedData;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to load prediction data: $e';
        _isLoading = false;
      });
    }
  }

  void _onStockSelected(String symbol) {
    setState(() {
      _selectedStock = symbol;
    });
    _loadPredictionData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Search
            Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Stock Predictions',
                              style: AppTheme.lightTheme.textTheme.headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color:
                                    AppTheme.lightTheme.colorScheme.onSurface,
                              ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              'AI-Powered Analysis',
                              style: AppTheme.lightTheme.textTheme.bodyMedium
                                  ?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _loadPredictionData,
                        icon: Icon(
                          Icons.refresh,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  StockSearchWidget(
                    onStockSelected: _onStockSelected,
                    selectedStock: _selectedStock,
                  ),
                ],
              ),
            ),

            // Tabs
            Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline.withValues(
                    alpha: 0.2,
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: AppTheme.lightTheme.colorScheme.onPrimary,
                unselectedLabelColor: AppTheme.lightTheme.colorScheme.onSurface,
                labelStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Analysis'),
                  Tab(text: 'Watchlist'),
                ],
              ),
            ),

            // Tab Content
            Expanded(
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
                            'Analyzing stock data...',
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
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
                                onPressed: _loadPredictionData,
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
                                    color: AppTheme
                                        .lightTheme.colorScheme.onPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            // Overview Tab
                            SingleChildScrollView(
                              padding: EdgeInsets.all(4.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  StockPriceHeaderWidget(
                                    stockSymbol: _selectedStock,
                                    currentPrice: (_predictionData?['stock']
                                                ?['currentPrice'] as num?)
                                            ?.toDouble() ??
                                        0.0,
                                    changePercentage: (_predictionData?['stock']
                                                ?['changePercentage'] as num?)
                                            ?.toDouble() ??
                                        0.0,
                                    predictionConfidence:
                                        (_predictionData?['stock']
                                                    ?['confidence'] as num?)
                                                ?.toDouble() ??
                                            0.0,
                                  ),
                                  SizedBox(height: 3.h),
                                  PredictionChartWidget(
                                    stockSymbol: _selectedStock,
                                  ),
                                  SizedBox(height: 3.h),
                                  PredictionSummaryWidget(
                                    stockSymbol: _selectedStock,
                                    currentPrice: (_predictionData?['stock']
                                                ?['currentPrice'] as num?)
                                            ?.toDouble() ??
                                        0.0,
                                    predictedPrice:
                                        (_predictionData?['prediction']
                                                    ?['predictedPrice'] as num?)
                                                ?.toDouble() ??
                                            0.0,
                                    confidence: (_predictionData?['prediction']
                                                ?['confidence'] as num?)
                                            ?.toDouble() ??
                                        0.0,
                                  ),
                                ],
                              ),
                            ),

                            // Analysis Tab
                            SingleChildScrollView(
                              padding: EdgeInsets.all(4.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TechnicalIndicatorsWidget(
                                    stockSymbol: _selectedStock,
                                  ),
                                  SizedBox(height: 3.h),
                                  _buildAnalysisSection(
                                    'AI Analysis',
                                    _predictionData?['analysis'] ??
                                        'No analysis available',
                                  ),
                                  SizedBox(height: 3.h),
                                  _buildAnalysisSection(
                                    'Risk Factors',
                                    _predictionData?['risks'] ??
                                        'No risk factors available',
                                  ),
                                ],
                              ),
                            ),

                            // Watchlist Tab
                            SingleChildScrollView(
                              padding: EdgeInsets.all(4.w),
                              child: WatchlistWidget(
                                onStockSelected: _onStockSelected,
                                selectedStock: _selectedStock,
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisSection(String title, String content) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            content,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
