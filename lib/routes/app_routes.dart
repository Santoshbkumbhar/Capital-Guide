import '../access.dart';
import '../quotes.dart';
import 'package:flutter/material.dart';
import '../presentation/dashboard_screen/dashboard_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';

import '../presentation/risk_profiling_screen/risk_profiling_screen.dart';
import '../presentation/investment_recommendations_screen/investment_recommendations_screen.dart';
import '../presentation/stock_prediction_screen/stock_prediction_screen.dart';

import '../presentation/finance_chatbot_screen/finance_chatbot_screen.dart';
import '../presentation/portfolio_planning_screen/portfolio_planning_screen.dart';
import '../presentation/user_profile_screen/user_profile_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String authentication = '/authentication';
  static const String dashboard = '/dashboard';
  static const String riskProfiling = '/risk-profiling';
  static const String investmentRecommendations =
      '/investment-recommendations-screen';
  static const String stockPrediction = '/stock-prediction-screen';
  static const String liveMarket = '/live-market-screen';
  static const String chatbot = '/finance-chatbot-screen';
  static const String portfolioPlanning = '/portfolio-planning-screen';
  static const String userProfile = '/user-profile-screen';

  static Map<String, WidgetBuilder> get routes => {
        splash: (context) => const SplashScreen(),
        authentication: (context) => const Access(),
        dashboard: (context) => const DashboardScreen(),
        riskProfiling: (context) => const RiskProfilingScreen(),
        investmentRecommendations: (context) =>
            const InvestmentRecommendationsScreen(),
        stockPrediction: (context) => const StockPredictionScreen(),
        liveMarket: (context) => const Quotes(),
        chatbot: (context) => const FinanceChatbotScreen(),
        portfolioPlanning: (context) => const PortfolioPlanningScreen(),
        userProfile: (context) => const UserProfileScreen(),
      };

  static String get initialRoute => splash;
}

