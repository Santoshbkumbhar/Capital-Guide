import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/filter_chips_widget.dart';
import './widgets/investment_recommendation_card_widget.dart';
import './widgets/risk_profile_badge_widget.dart';

class InvestmentRecommendationsScreen extends StatefulWidget {
  const InvestmentRecommendationsScreen({Key? key}) : super(key: key);

  @override
  State<InvestmentRecommendationsScreen> createState() =>
      _InvestmentRecommendationsScreenState();
}

class _InvestmentRecommendationsScreenState
    extends State<InvestmentRecommendationsScreen> {
  // Removed unused field
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  Map<String, dynamic>? _userProfile;
  List<dynamic> _recommendations = [];
  Map<String, dynamic>? _aiRecommendations;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final profile = {
        'risk_profile': 'moderate',
        'monthly_sip_amount': 5000,
      };
      final aiRecs = {
        'summary':
            'Diversified portfolio for a moderate risk profile with broad equity exposure and balancing debt/gold.'
      };
      if (mounted) {
        setState(() {
          _userProfile = profile;
          _recommendations = _buildSampleRecommendations();
          _aiRecommendations = aiRecs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Failed to load recommendations';
          _isLoading = false;
        });
      }
    }
  }

  List<dynamic> _getFilteredRecommendations() {
    if (_selectedFilter == 'All') {
      return _recommendations;
    }
    return _recommendations.where((rec) {
      final instrument = rec['financial_instruments'] as Map<String, dynamic>?;
      if (instrument == null) return false;
      final rawType = instrument['instrument_type']?.toString() ?? '';
      final label = _instrumentTypeLabel(rawType);
      return label == _selectedFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Investment Recommendations',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        leading: null,
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () {
              // Skip to next step in onboarding flow
              Navigator.pushReplacementNamed(context, AppRoutes.liveMarket);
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
      body: RefreshIndicator(
        onRefresh: _loadRecommendations,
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
                      'Loading recommendations...',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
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
                          onPressed: _loadRecommendations,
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
                              color: AppTheme.lightTheme.colorScheme.onPrimary,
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
                      // User Profile Badge
                      if (_userProfile != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: RiskProfileBadgeWidget(
                              riskProfile:
                                  _userProfile!['risk_profile'] ?? 'moderate',
                              monthlySipAmount:
                                  (_userProfile!['monthly_sip_amount'] ?? 0)
                                      .toDouble(),
                            ),
                          ),
                        ),

                      // AI Summary Card
                      if (_aiRecommendations != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.lightTheme.colorScheme.primary,
                                    AppTheme.lightTheme.colorScheme.secondary,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CustomIconWidget(
                                        iconName: 'psychology',
                                        color: Colors.white,
                                        size: 6.w,
                                      ),
                                      SizedBox(width: 2.w),
                                      Text(
                                        'AI-Powered Insights',
                                        style: AppTheme
                                            .lightTheme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    _aiRecommendations!['summary'] ??
                                        'Personalized recommendations based on your profile',
                                    style: AppTheme
                                        .lightTheme.textTheme.bodyMedium
                                        ?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      SliverToBoxAdapter(child: SizedBox(height: 3.h)),

                      // Filter Chips
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: FilterChipsWidget(
                            filters: const [
                              'All',
                              'Equity',
                              'Mutual Funds',
                              'ETF',
                              'ELSS',
                              'Balanced',
                              'Smallcap',
                              'International',
                              'Government Scheme',
                              'Commodity',
                              'Debt',
                            ],
                            selectedFilter: _selectedFilter,
                            onFilterSelected: (filter) {
                              setState(() {
                                _selectedFilter = filter;
                              });
                            },
                          ),
                        ),
                      ),

                      SliverToBoxAdapter(child: SizedBox(height: 2.h)),

                      // Recommendations List
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        sliver: _getFilteredRecommendations().isEmpty
                            ? SliverToBoxAdapter(
                                child: Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.lightTheme.colorScheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppTheme
                                          .lightTheme.colorScheme.outline
                                          .withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'No recommendations available',
                                      style: AppTheme
                                          .lightTheme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final recommendation =
                                        _getFilteredRecommendations()[index];
                                    return InvestmentRecommendationCardWidget(
                                      recommendation: recommendation,
                                      onStartSip: (rec) {
                                        // Implement SIP investment flow
                                      },
                                      onLearnMore: (rec) {
                                        // Implement learn more flow
                                      },
                                      onSkip: (rec) {
                                        // Implement skip flow
                                      },
                                    );
                                  },
                                  childCount:
                                      _getFilteredRecommendations().length,
                                ),
                              ),
                      ),

                      SliverToBoxAdapter(child: SizedBox(height: 10.h)),
                    ],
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
              // Navigate to Live Market screen as next step
              Navigator.pushReplacementNamed(context, AppRoutes.liveMarket);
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
                  'Continue to Live Market',
                  style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 2.w),
                CustomIconWidget(
                  iconName: 'arrow_forward',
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

  List<dynamic> _buildSampleRecommendations() {
    return [
      {
        'id': 'sample-1',
        'name': 'SBI Bluechip Fund',
        'risk': 'medium',
        'percentage': 30.0,
        'expectedReturns': 11.2,
        'explanation':
            'Large-cap focus suitable for moderate risk profiles with stable growth.',
        'tip': 'Ideal for long-term goals; consider monthly SIPs.',
        'financial_instruments': {
          'instrument_type': 'mutual_fund',
        },
      },
      {
        'id': 'sample-2',
        'name': 'Digital Gold',
        'risk': 'low',
        'percentage': 15.0,
        'expectedReturns': 8.0,
        'explanation':
            'Diversifies the portfolio and acts as a hedge against volatility.',
        'tip': 'Use gold to balance equity-heavy portfolios.',
        'financial_instruments': {
          'instrument_type': 'gold',
        },
      },
      {
        'id': 'sample-3',
        'name': 'HDFC Bank Ltd',
        'risk': 'medium',
        'percentage': 25.0,
        'expectedReturns': 10.8,
        'explanation':
            'Solid fundamentals and consistent performance suitable for core allocation.',
        'tip': 'Prefer staggered buying during market dips.',
        'financial_instruments': {
          'instrument_type': 'equity',
        },
      },
      {
        'id': 'sample-4',
        'name': 'Government Savings Scheme',
        'risk': 'low',
        'percentage': 20.0,
        'expectedReturns': 7.5,
        'explanation':
            'Capital protection with assured returns aligns with conservative goals.',
        'tip': 'Use for emergency fund and short-term needs.',
        'financial_instruments': {
          'instrument_type': 'government_scheme',
        },
      },
      {
        'id': 'sample-5',
        'name': 'Corporate Debt Fund',
        'risk': 'low',
        'percentage': 10.0,
        'expectedReturns': 9.0,
        'explanation': 'Income-oriented allocation to smooth overall returns.',
        'tip': 'Match duration with your investment horizon.',
        'financial_instruments': {
          'instrument_type': 'debt_fund',
        },
      },
      {
        'id': 'sample-6',
        'name': 'NIFTY 50 ETF',
        'risk': 'medium',
        'percentage': 10.0,
        'expectedReturns': 10.0,
        'explanation': 'Low-cost index exposure for core portfolio.',
        'tip': 'Use ETFs for passive broad-market exposure.',
        'financial_instruments': {
          'instrument_type': 'etf',
        },
      },
      {
        'id': 'sample-7',
        'name': 'ELSS Tax Saver Fund',
        'risk': 'medium',
        'percentage': 5.0,
        'expectedReturns': 12.0,
        'explanation': 'Equity-linked savings with tax benefits under 80C.',
        'tip': 'Lock-in 3 years; ideal for tax planning.',
        'financial_instruments': {
          'instrument_type': 'elss',
        },
      },
      {
        'id': 'sample-8',
        'name': 'Balanced Advantage Fund',
        'risk': 'medium',
        'percentage': 5.0,
        'expectedReturns': 10.5,
        'explanation': 'Dynamic equity-debt allocation to manage volatility.',
        'tip': 'Smooth returns across market cycles.',
        'financial_instruments': {
          'instrument_type': 'balanced_fund',
        },
      },
      {
        'id': 'sample-9',
        'name': 'Smallcap Opportunity Fund',
        'risk': 'high',
        'percentage': 5.0,
        'expectedReturns': 15.0,
        'explanation': 'Higher growth potential with higher volatility.',
        'tip': 'Invest via SIP; be prepared for drawdowns.',
        'financial_instruments': {
          'instrument_type': 'smallcap_fund',
        },
      },
      {
        'id': 'sample-10',
        'name': 'International Index Fund',
        'risk': 'medium',
        'percentage': 5.0,
        'expectedReturns': 11.0,
        'explanation': 'Global diversification reduces India-specific risk.',
        'tip': 'Use for currency and geography diversification.',
        'financial_instruments': {
          'instrument_type': 'international_fund',
        },
      },
    ];
  }

  String _instrumentTypeLabel(String raw) {
    switch (raw.toLowerCase()) {
      case 'equity':
        return 'Equity';
      case 'mutual_fund':
        return 'Mutual Funds';
      case 'etf':
        return 'ETF';
      case 'elss':
        return 'ELSS';
      case 'balanced_fund':
        return 'Balanced';
      case 'smallcap_fund':
        return 'Smallcap';
      case 'international_fund':
        return 'International';
      case 'government_scheme':
        return 'Government Scheme';
      case 'gold':
        return 'Commodity';
      case 'debt_fund':
        return 'Debt';
      default:
        return raw;
    }
  }
}
