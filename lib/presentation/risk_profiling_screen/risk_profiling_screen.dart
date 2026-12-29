import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../core/app_export.dart';
import '../../services/supabase_service.dart';
import './widgets/navigation_buttons_widget.dart';
import './widgets/progress_indicator_widget.dart';
import './widgets/question_card_widget.dart';
import './widgets/risk_profile_summary_widget.dart';

class RiskProfilingScreen extends StatefulWidget {
  const RiskProfilingScreen({Key? key}) : super(key: key);

  @override
  State<RiskProfilingScreen> createState() => _RiskProfilingScreenState();
}

class _RiskProfilingScreenState extends State<RiskProfilingScreen>
    with TickerProviderStateMixin {
  int currentQuestionIndex = 0;
  bool isLoading = false;
  bool showSummary = false;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnimation;

  // User responses storage
  Map<int, dynamic> userResponses = {};

  // Mock questionnaire data
  final List<Map<String, dynamic>> questions = [
    {
      "id": 0,
      "question": "What is your age group?",
      "type": "single",
      "options": [
        "18-25 years",
        "26-35 years",
        "36-45 years",
        "46-55 years",
        "Above 55 years",
      ],
    },
    {
      "id": 1,
      "question": "What is your monthly income range?",
      "type": "slider",
      "minValue": 25000.0,
      "maxValue": 200000.0,
      "options": [],
    },
    {
      "id": 2,
      "question": "How much do you currently have in savings?",
      "type": "single",
      "options": [
        "Less than ₹1 lakh",
        "₹1-5 lakhs",
        "₹5-10 lakhs",
        "₹10-25 lakhs",
        "More than ₹25 lakhs",
      ],
    },
    {
      "id": 3,
      "question": "What is your investment time horizon?",
      "type": "single",
      "options": [
        "Less than 1 year",
        "1-3 years",
        "3-5 years",
        "5-10 years",
        "More than 10 years",
      ],
    },
    {
      "id": 4,
      "question":
          "What are your primary financial goals? (Select all that apply)",
      "type": "multiple",
      "options": [
        "Retirement planning",
        "Child's education",
        "Buying a house",
        "Wealth creation",
        "Emergency fund",
        "Tax saving",
      ],
    },
    {
      "id": 5,
      "question":
          "If your investment loses 20% value in a month, what would you do?",
      "type": "single",
      "options": [
        "Sell immediately to prevent further losses",
        "Hold and wait for recovery",
        "Buy more at lower prices",
        "Consult a financial advisor",
        "Panic and stop investing",
      ],
    },
    {
      "id": 6,
      "question": "How familiar are you with investment products?",
      "type": "single",
      "options": [
        "Complete beginner",
        "Basic knowledge (FD, PPF)",
        "Moderate (Mutual funds, stocks)",
        "Advanced (Options, derivatives)",
        "Expert level",
      ],
    },
    {
      "id": 7,
      "question": "What percentage of your income can you invest monthly?",
      "type": "single",
      "options": [
        "Less than 10%",
        "10-20%",
        "20-30%",
        "30-40%",
        "More than 40%",
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeInOut),
    );

    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _celebrationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );

    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  void _handleOptionSelected(String option) {
    setState(() {
      userResponses[currentQuestionIndex] = option;
    });
    HapticFeedback.selectionClick();
  }

  void _handleMultipleOptionToggle(String option) {
    setState(() {
      List<String> currentSelections =
          (userResponses[currentQuestionIndex] as List<String>?) ?? [];

      if (currentSelections.contains(option)) {
        currentSelections.remove(option);
      } else {
        currentSelections.add(option);
      }

      userResponses[currentQuestionIndex] = currentSelections;
    });
    HapticFeedback.selectionClick();
  }

  void _handleSliderChanged(double value) {
    setState(() {
      userResponses[currentQuestionIndex] = value;
    });
  }

  bool _canProceedToNext() {
    final currentQuestion = questions[currentQuestionIndex];
    final response = userResponses[currentQuestionIndex];

    if (currentQuestion["type"] == "multiple") {
      return response != null && (response as List).isNotEmpty;
    }

    return response != null;
  }

  void _goToNextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        _slideController.reset();
        _slideController.forward();
      });
    } else {
      _completeQuestionnaire();
    }
  }

  void _goToPreviousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
        _slideController.reset();
        _slideController.forward();
      });
    }
  }

  Future<void> _completeQuestionnaire() async {
    setState(() {
      isLoading = true;
    });

    final rp = _calculateRiskProfile();
    try {
      final prefs = await SharedPreferences.getInstance();
      Map<String, dynamic> profile = {};
      final text = prefs.getString('user_profile');
      if (text != null && text.isNotEmpty) {
        try {
          profile = jsonDecode(text) as Map<String, dynamic>;
        } catch (_) {}
      }
      profile['risk_profile'] = rp['profile'].toString().toLowerCase();
      profile['risk_score'] = rp['score'];
      await prefs.setString('user_profile', jsonEncode(profile));
      await SupabaseService().updateRiskProfile(
        riskScore: rp['score'] as int,
        riskProfile: rp['profile'].toString().toLowerCase(),
        responses: userResponses,
      );
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      isLoading = false;
      showSummary = true;
    });
    _celebrationController.forward();
  }

  Map<String, dynamic> _calculateRiskProfile() {
    int riskScore = 0;

    // Age scoring (0: 18-25, 1: 26-35, 2: 36-45, 3: 46-55, 4: 55+)
    final ageResponse = userResponses[0] as String?;
    if (ageResponse == "18-25 years")
      riskScore += 4;
    else if (ageResponse == "26-35 years")
      riskScore += 3;
    else if (ageResponse == "36-45 years")
      riskScore += 2;
    else if (ageResponse == "46-55 years") riskScore += 1;

    // Income scoring (higher income = higher risk tolerance)
    final incomeResponse = userResponses[1] as double?;
    if (incomeResponse != null) {
      if (incomeResponse >= 150000)
        riskScore += 4;
      else if (incomeResponse >= 100000)
        riskScore += 3;
      else if (incomeResponse >= 75000)
        riskScore += 2;
      else if (incomeResponse >= 50000) riskScore += 1;
    }

    // Investment horizon scoring
    final horizonResponse = userResponses[3] as String?;
    if (horizonResponse == "More than 10 years")
      riskScore += 4;
    else if (horizonResponse == "5-10 years")
      riskScore += 3;
    else if (horizonResponse == "3-5 years")
      riskScore += 2;
    else if (horizonResponse == "1-3 years") riskScore += 1;

    // Risk tolerance scenario scoring
    final riskResponse = userResponses[5] as String?;
    if (riskResponse == "Buy more at lower prices")
      riskScore += 4;
    else if (riskResponse == "Hold and wait for recovery")
      riskScore += 3;
    else if (riskResponse == "Consult a financial advisor")
      riskScore += 2;
    else if (riskResponse == "Sell immediately to prevent further losses")
      riskScore += 1;

    // Knowledge scoring
    final knowledgeResponse = userResponses[6] as String?;
    if (knowledgeResponse == "Expert level")
      riskScore += 4;
    else if (knowledgeResponse == "Advanced (Options, derivatives)")
      riskScore += 3;
    else if (knowledgeResponse == "Moderate (Mutual funds, stocks)")
      riskScore += 2;
    else if (knowledgeResponse == "Basic knowledge (FD, PPF)") riskScore += 1;

    // Investment capacity scoring
    final capacityResponse = userResponses[7] as String?;
    if (capacityResponse == "More than 40%")
      riskScore += 4;
    else if (capacityResponse == "30-40%")
      riskScore += 3;
    else if (capacityResponse == "20-30%")
      riskScore += 2;
    else if (capacityResponse == "10-20%") riskScore += 1;

    // Determine risk profile based on total score
    if (riskScore >= 18) {
      return {
        "profile": "Aggressive",
        "score": riskScore,
        "color": const Color(0xFF2E7D32),
        "description":
            "You have a high risk tolerance and are comfortable with market volatility for potentially higher returns. You're suitable for equity-heavy portfolios and growth-oriented investments.",
        "hindiDescription":
            "आपमें उच्च जोखिम सहनशीलता है और संभावित उच्च रिटर्न के लिए बाजार की अस्थिरता के साथ सहज हैं।",
        "characteristics": [
          "Comfortable with 15-20% portfolio fluctuations",
          "Long-term investment horizon (10+ years)",
          "Focus on wealth creation and growth",
          "Suitable for 70-80% equity allocation",
          "Can handle temporary losses for higher gains",
        ],
      };
    } else if (riskScore >= 12) {
      return {
        "profile": "Moderate",
        "score": riskScore,
        "color": const Color(0xFF1976D2),
        "description":
            "You prefer a balanced approach with moderate risk and steady returns. You're suitable for a mix of equity and debt investments with regular portfolio reviews.",
        "hindiDescription":
            "आप मध्यम जोखिम और स्थिर रिटर्न के साथ संतुलित दृष्टिकोण पसंद करते हैं।",
        "characteristics": [
          "Comfortable with 8-12% portfolio fluctuations",
          "Medium-term investment horizon (5-10 years)",
          "Balance between growth and stability",
          "Suitable for 50-60% equity allocation",
          "Regular portfolio monitoring preferred",
        ],
      };
    } else {
      return {
        "profile": "Conservative",
        "score": riskScore,
        "color": const Color(0xFFF57C00),
        "description":
            "You prioritize capital preservation over high returns and prefer low-risk investments. You're suitable for debt-heavy portfolios with guaranteed returns.",
        "hindiDescription":
            "आप उच्च रिटर्न की तुलना में पूंजी संरक्षण को प्राथमिकता देते हैं और कम जोखिम वाले निवेश पसंद करते हैं।",
        "characteristics": [
          "Comfortable with 3-5% portfolio fluctuations",
          "Short to medium-term horizon (1-5 years)",
          "Focus on capital preservation",
          "Suitable for 20-30% equity allocation",
          "Preference for guaranteed returns",
        ],
      };
    }
  }

  void _navigateToDashboard() {
    // After completing risk profiling, navigate to investment recommendations
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.investmentRecommendations,
    );
  }

  String _getEstimatedTime() {
    final remainingQuestions = questions.length - currentQuestionIndex;
    final estimatedMinutes = (remainingQuestions * 0.5).ceil();
    return "${estimatedMinutes}min left";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        elevation: 0,
        leading: currentQuestionIndex > 0 && !showSummary
            ? IconButton(
                onPressed: _goToPreviousQuestion,
                icon: CustomIconWidget(
                  iconName: 'arrow_back',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 24,
                ),
              )
            : null,
        title: Text(
          showSummary ? 'Risk Profile Complete' : 'Risk Assessment',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!showSummary)
            TextButton(
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.dashboard,
              ),
              child: Text(
                'Skip',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: showSummary ? _buildSummaryView() : _buildQuestionnaireView(),
      ),
    );
  }

  Widget _buildQuestionnaireView() {
    final currentQuestion = questions[currentQuestionIndex];

    return Column(
      children: [
        // Progress Indicator
        ProgressIndicatorWidget(
          currentStep: currentQuestionIndex + 1,
          totalSteps: questions.length,
          estimatedTime: _getEstimatedTime(),
        ),

        // Question Content
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: SlideTransition(
              position: _slideAnimation,
              child: QuestionCardWidget(
                question: currentQuestion["question"],
                options: (currentQuestion["options"] as List).cast<String>(),
                selectedOption: currentQuestion["type"] == "single"
                    ? userResponses[currentQuestionIndex] as String?
                    : null,
                onOptionSelected: _handleOptionSelected,
                questionType: currentQuestion["type"],
                sliderValue: currentQuestion["type"] == "slider"
                    ? userResponses[currentQuestionIndex] as double?
                    : null,
                onSliderChanged: currentQuestion["type"] == "slider"
                    ? _handleSliderChanged
                    : null,
                minValue: currentQuestion["minValue"] as double?,
                maxValue: currentQuestion["maxValue"] as double?,
                selectedMultipleOptions: currentQuestion["type"] == "multiple"
                    ? (userResponses[currentQuestionIndex] as List<String>?)
                    : null,
                onMultipleOptionToggle: currentQuestion["type"] == "multiple"
                    ? _handleMultipleOptionToggle
                    : null,
              ),
            ),
          ),
        ),

        // Navigation Buttons
        NavigationButtonsWidget(
          canGoBack: currentQuestionIndex > 0,
          canGoNext: _canProceedToNext(),
          onBack: _goToPreviousQuestion,
          onNext: _goToNextQuestion,
          nextButtonText: currentQuestionIndex == questions.length - 1
              ? 'Complete Profile'
              : 'Next',
          isLoading: isLoading,
        ),
      ],
    );
  }

  Widget _buildSummaryView() {
    final riskProfile = _calculateRiskProfile();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        children: [
          ScaleTransition(
            scale: _celebrationAnimation,
            child: RiskProfileSummaryWidget(
              riskProfile: riskProfile["profile"],
              description: riskProfile["description"],
              hindiDescription: riskProfile["hindiDescription"],
              characteristics:
                  (riskProfile["characteristics"] as List).cast<String>(),
              profileColor: riskProfile["color"],
            ),
          ),
          SizedBox(height: 4.h),

          // Action Buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _navigateToDashboard,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Personalized Recommendations',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 2.w),
                        CustomIconWidget(
                          iconName: 'trending_up',
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        showSummary = false;
                        currentQuestionIndex = 0;
                        userResponses.clear();
                        _slideController.reset();
                        _slideController.forward();
                        _celebrationController.reset();
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Retake Assessment',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
