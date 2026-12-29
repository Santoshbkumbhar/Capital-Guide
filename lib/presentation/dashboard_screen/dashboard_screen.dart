import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/supabase_service.dart';
import './widgets/market_ticker.dart';
import './widgets/portfolio_value_card.dart';
import './widgets/quick_access_widget.dart';
import './widgets/recent_transaction_item.dart';
import './widgets/recommendation_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  Map<String, dynamic>? _userProfile;
  List<dynamic> _recommendations = [];
  List<dynamic> _recentTransactions = [];
  Map<String, dynamic>? _portfolioStats;
  List<Map<String, dynamic>> _marketData = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      Map<String, dynamic>? profile;
      try {
        profile = await SupabaseService().getUserProfile();
        if (profile != null) {
          await prefs.setString('user_profile', jsonEncode(profile));
        }
      } catch (_) {
        // Fall back to the local cache when the network/session is unavailable.
      }
      if (profile == null) {
        final text = prefs.getString('user_profile');
        if (text != null && text.isNotEmpty) {
          try {
            profile = jsonDecode(text) as Map<String, dynamic>;
          } catch (_) {}
        }
      }

      await Future.delayed(const Duration(milliseconds: 200));
      if (mounted) {
        setState(() {
          _userProfile = profile ?? {'full_name': 'User'};
          _recommendations = [];
          _recentTransactions = [];
          _portfolioStats = {
            'total_value': 0.0,
            'today_change': 0.0,
            'today_change_percentage': 0.0,
          };
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = false;
          _errorMessage = '';
          _isLoading = false;
        });
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        // Dashboard - already here
        break;
      case 1:
        Navigator.pushNamed(context, '/live-market-screen');
        break;
      case 2:
        Navigator.pushNamed(context, '/investment-recommendations-screen');
        break;
      case 3:
        Navigator.pushNamed(context, '/finance-chatbot-screen');
        break;
      case 4:
        Navigator.pushNamed(context, '/user-profile-screen');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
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
                        'Loading your dashboard...',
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
                            onPressed: _loadDashboardData,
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
                        // Header
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Welcome back,',
                                            style: AppTheme
                                                .lightTheme.textTheme.bodyMedium
                                                ?.copyWith(
                                              color: AppTheme.lightTheme
                                                  .colorScheme.onSurface
                                                  .withValues(alpha: 0.7),
                                            ),
                                          ),
                                          Text(
                                            _deriveDisplayName(),
                                            style: AppTheme.lightTheme.textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.lightTheme
                                                  .colorScheme.onSurface,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/user-profile-screen',
                                        );
                                      },
                                      icon: CircleAvatar(
                                        radius: 6.w,
                                        backgroundColor: AppTheme
                                            .lightTheme.colorScheme.primary
                                            .withValues(alpha: 0.1),
                                        child: CustomIconWidget(
                                          iconName: 'person',
                                          color: AppTheme
                                              .lightTheme.colorScheme.primary,
                                          size: 6.w,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Market Ticker
                        SliverToBoxAdapter(
                          child: MarketTicker(
                            marketData: _marketData.isEmpty
                                ? _sampleTickerData()
                                : _marketData,
                          ),
                        ),

                        // Trending Stocks (Demo)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 1.h),
                                Text(
                                  'Trending Stocks',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme
                                        .lightTheme.colorScheme.onSurface,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: _sampleStocks().map((s) {
                                      final isUp =
                                          (s['changePercent'] as num) >= 0;
                                      final color = isUp
                                          ? AppTheme
                                              .lightTheme.colorScheme.primary
                                          : AppTheme
                                              .lightTheme.colorScheme.error;
                                      return Container(
                                        margin: EdgeInsets.only(right: 3.w),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 4.w, vertical: 2.h),
                                        decoration: BoxDecoration(
                                          color: AppTheme
                                              .lightTheme.colorScheme.surface,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppTheme
                                                .lightTheme.colorScheme.outline
                                                .withValues(alpha: 0.15),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.lightTheme
                                                  .colorScheme.shadow,
                                              blurRadius: 4,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              s['name'] as String,
                                              style: AppTheme.lightTheme
                                                  .textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 0.5.h),
                                            Row(
                                              children: [
                                                Text(
                                                  '₹${(s['price'] as num).toStringAsFixed(2)}',
                                                  style: AppTheme.lightTheme
                                                      .textTheme.bodyLarge
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: AppTheme.lightTheme
                                                        .colorScheme.onSurface,
                                                  ),
                                                ),
                                                SizedBox(width: 2.w),
                                                Row(
                                                  children: [
                                                    CustomIconWidget(
                                                      iconName: isUp
                                                          ? 'trending_up'
                                                          : 'trending_down',
                                                      color: color,
                                                      size: 16,
                                                    ),
                                                    SizedBox(width: 1.w),
                                                    Text(
                                                      '${(s['changePercent'] as num).toStringAsFixed(2)}%',
                                                      style: AppTheme.lightTheme
                                                          .textTheme.bodyMedium
                                                          ?.copyWith(
                                                        color: color,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Portfolio Value Card
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: PortfolioValueCard(
                              totalValue:
                                  (_portfolioStats?['total_value'] as num?)
                                          ?.toDouble() ??
                                      0.0,
                              todayChange:
                                  (_portfolioStats?['today_change'] as num?)
                                          ?.toDouble() ??
                                      0.0,
                              todayChangePercentage:
                                  (_portfolioStats?['today_change_percentage']
                                              as num?)
                                          ?.toDouble() ??
                                      0.0,
                            ),
                          ),
                        ),

                        // Quick Access
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: QuickAccessWidget(
                              title: 'Quick Action',
                              subtitle: 'Tap to access',
                              iconName: 'flash_on',
                              progress: 0.5,
                              onTap: () {},
                            ),
                          ),
                        ),

                        // Recommendations Section
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Recommended for You',
                                      style: AppTheme
                                          .lightTheme.textTheme.titleLarge
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/investment-recommendations-screen',
                                        );
                                      },
                                      child: Text(
                                        'View All',
                                        style: AppTheme
                                            .lightTheme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: AppTheme
                                              .lightTheme.colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                _recommendations.isEmpty
                                    ? Column(
                                        children: _demoRecommendations()
                                            .map<Widget>(
                                              (r) => RecommendationCard(
                                                title: r['title'] as String,
                                                description:
                                                    r['description'] as String,
                                                allocation:
                                                    (r['allocation'] as num)
                                                        .toDouble(),
                                                expectedReturn:
                                                    (r['expected_return']
                                                            as num)
                                                        .toDouble(),
                                                riskLevel:
                                                    r['risk_level'] as String,
                                                category:
                                                    r['category'] as String,
                                                onInvestTap: () {},
                                              ),
                                            )
                                            .toList(),
                                      )
                                    : Column(
                                        children: _recommendations
                                            .take(3)
                                            .map<Widget>(
                                              (recommendation) =>
                                                  RecommendationCard(
                                                title:
                                                    recommendation['title'] ??
                                                        '',
                                                description: recommendation[
                                                        'description'] ??
                                                    '',
                                                allocation: (recommendation[
                                                                'allocation']
                                                            as num?)
                                                        ?.toDouble() ??
                                                    0.0,
                                                expectedReturn: (recommendation[
                                                                'expected_return']
                                                            as num?)
                                                        ?.toDouble() ??
                                                    0.0,
                                                riskLevel: recommendation[
                                                        'risk_level'] ??
                                                    'Low',
                                                category: recommendation[
                                                        'category'] ??
                                                    '',
                                                onInvestTap: () {},
                                              ),
                                            )
                                            .toList(),
                                      ),
                              ],
                            ),
                          ),
                        ),

                        // Recent Transactions
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Recent Transactions',
                                      style: AppTheme
                                          .lightTheme.textTheme.titleLarge
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                _recentTransactions.isEmpty
                                    ? Container(
                                        padding: EdgeInsets.all(4.w),
                                        decoration: BoxDecoration(
                                          color: AppTheme
                                              .lightTheme.colorScheme.surface,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppTheme
                                                .lightTheme.colorScheme.outline
                                                .withValues(alpha: 0.2),
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'No recent transactions',
                                            style: AppTheme
                                                .lightTheme.textTheme.bodyMedium
                                                ?.copyWith(
                                              color: AppTheme.lightTheme
                                                  .colorScheme.onSurface
                                                  .withValues(alpha: 0.6),
                                            ),
                                          ),
                                        ),
                                      )
                                    : Column(
                                        children: _recentTransactions
                                            .map<Widget>(
                                              (transaction) =>
                                                  RecentTransactionItem(
                                                title:
                                                    transaction['title'] ?? '',
                                                subtitle:
                                                    transaction['subtitle'] ??
                                                        '',
                                                amount: (transaction['amount']
                                                            as num?)
                                                        ?.toDouble() ??
                                                    0.0,
                                                type: transaction['type'] ?? '',
                                                date: DateTime.tryParse(
                                                        transaction['date'] ??
                                                            '') ??
                                                    DateTime.now(),
                                                status:
                                                    transaction['status'] ?? '',
                                                onViewDetails: () {},
                                              ),
                                            )
                                            .toList(),
                                      ),
                              ],
                            ),
                          ),
                        ),

                        SliverToBoxAdapter(child: SizedBox(height: 10.h)),
                      ],
                    ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        selectedItemColor: AppTheme.lightTheme.colorScheme.primary,
        unselectedItemColor:
            AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.6),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up_outlined),
            activeIcon: Icon(Icons.trending_up),
            label: 'Market',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outlined),
            activeIcon: Icon(Icons.lightbulb),
            label: 'Invest',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined),
            activeIcon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  String _deriveDisplayName() {
    final name = _userProfile?['full_name']?.toString();
    if (name != null && name.isNotEmpty) return name;
    return 'User';
  }

  List<Map<String, dynamic>> _sampleTickerData() {
    return [
      {
        'name': 'NIFTY 50',
        'price': 23104.25,
        'change': 96.58,
        'changePercent': 0.42,
      },
      {
        'name': 'SENSEX',
        'price': 76582.18,
        'change': 268.41,
        'changePercent': 0.35,
      },
      {
        'name': 'RELIANCE',
        'price': 2450.50,
        'change': 44.62,
        'changePercent': 1.85,
      },
    ];
  }

  List<Map<String, dynamic>> _sampleStocks() {
    return [
      {
        'name': 'RELIANCE',
        'price': 2450.50,
        'changePercent': 1.85,
      },
      {
        'name': 'TCS',
        'price': 3585.20,
        'changePercent': 1.12,
      },
      {
        'name': 'HDFCBANK',
        'price': 1650.75,
        'changePercent': 0.98,
      },
    ];
  }

  List<Map<String, dynamic>> _demoRecommendations() {
    return [
      {
        'title': 'NIFTY 50 Index Fund',
        'description':
            'Low-cost diversified exposure to top 50 Indian companies.',
        'allocation': 40,
        'expected_return': 12,
        'risk_level': 'Low',
        'category': 'Mutual Fund',
      },
      {
        'title': 'Banking Sector ETF',
        'description': 'Focused exposure to leading Indian banks for growth.',
        'allocation': 30,
        'expected_return': 14,
        'risk_level': 'Medium',
        'category': 'ETF',
      },
      {
        'title': 'PPF (Public Provident Fund)',
        'description':
            'Guaranteed returns with tax benefits under Section 80C.',
        'allocation': 30,
        'expected_return': 7,
        'risk_level': 'Low',
        'category': 'Government Scheme',
      },
    ];
  }
}
