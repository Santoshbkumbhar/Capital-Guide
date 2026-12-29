import 'package:flutter/material.dart';

import './widgets/asset_allocation_chart_widget.dart';
import './widgets/goal_card_widget.dart';
import './widgets/portfolio_summary_widget.dart';
import './widgets/sip_calculator_widget.dart';

class PortfolioPlanningScreen extends StatefulWidget {
  const PortfolioPlanningScreen({Key? key}) : super(key: key);

  @override
  State<PortfolioPlanningScreen> createState() =>
      _PortfolioPlanningScreenState();
}

class _PortfolioPlanningScreenState extends State<PortfolioPlanningScreen> {
  bool _isLoading = true;
  int _currentStep = 0;

  Map<String, dynamic>? _userProfile;
  Map<String, dynamic> _planningData = {
    'goal': '',
    'targetAmount': 0.0,
    'timeline': 10,
    'allocation': {
      'equity': 60.0,
      'debt': 30.0,
      'gold': 5.0,
      'liquid': 5.0,
    },
  };

  String _aiRecommendation = '';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _userProfile = {
        'risk_profile': 'moderate',
        'monthly_income': 75000,
      };
      _isLoading = false;
    });
  }

  Future<void> _getAIRecommendation() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _aiRecommendation =
          'Suggested allocation: Equity 60%, Debt 30%, Gold 5%, Liquid 5%. '
          'For goal "${_planningData['goal']}", consider a monthly SIP aligned to timeline '
          'of ${_planningData['timeline']} years. Review tax efficiency with PPF/NPS. '
          'This is an offline demo recommendation.';
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio Planning'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  _buildProgressIndicator(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: _buildStepContent(),
                    ),
                  ),
                  _buildNavigationButtons(),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildStepIndicator(0, 'Goal'),
          Expanded(child: _buildProgressLine(0)),
          _buildStepIndicator(1, 'Risk'),
          Expanded(child: _buildProgressLine(1)),
          _buildStepIndicator(2, 'Allocation'),
          Expanded(child: _buildProgressLine(2)),
          _buildStepIndicator(3, 'Review'),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = step <= _currentStep;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Theme.of(context).primaryColor : Colors.grey[300],
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? Theme.of(context).primaryColor : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressLine(int step) {
    final isActive = step < _currentStep;
    return Container(
      height: 2,
      color: isActive ? Theme.of(context).primaryColor : Colors.grey[300],
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildGoalSelectionStep();
      case 1:
        return _buildRiskAssessmentStep();
      case 2:
        return _buildAssetAllocationStep();
      case 3:
        return _buildReviewStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildGoalSelectionStep() {
    final goals = [
      {
        'title': 'Retirement',
        'icon': Icons.elderly,
        'description': 'Build corpus for comfortable retirement',
      },
      {
        'title': 'Child Education',
        'icon': Icons.school,
        'description': 'Save for your child\'s higher education',
      },
      {
        'title': 'Home Purchase',
        'icon': Icons.home,
        'description': 'Down payment for dream home',
      },
      {
        'title': 'Wealth Creation',
        'icon': Icons.trending_up,
        'description': 'Long-term wealth building',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Financial Goal',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 24),
        ...goals.map((goal) => GoalCardWidget(
              title: goal['title'] as String,
              icon: goal['icon'] as IconData,
              description: goal['description'] as String,
              isSelected: _planningData['goal'] == goal['title'],
              onTap: () {
                setState(() {
                  _planningData['goal'] = goal['title'];
                });
              },
            )),
        const SizedBox(height: 24),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Target Amount (₹)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.currency_rupee),
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            _planningData['targetAmount'] = double.tryParse(value) ?? 0.0;
          },
        ),
        const SizedBox(height: 16),
        Text('Timeline: ${_planningData['timeline']} years'),
        Slider(
          value: _planningData['timeline'].toDouble(),
          min: 1,
          max: 30,
          divisions: 29,
          label: '${_planningData['timeline']} years',
          onChanged: (value) {
            setState(() {
              _planningData['timeline'] = value.round();
            });
          },
        ),
      ],
    );
  }

  Widget _buildRiskAssessmentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Risk Assessment',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Current Risk Profile',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _userProfile?['risk_profile']?.toString().toUpperCase() ??
                    'MODERATE',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(_getRiskProfileDescription()),
            ],
          ),
        ),
      ],
    );
  }

  String _getRiskProfileDescription() {
    switch (_userProfile?['risk_profile']) {
      case 'conservative':
        return 'Conservative investors prefer stable, low-risk investments with predictable returns.';
      case 'aggressive':
        return 'Aggressive investors are comfortable with higher risk for potentially higher returns.';
      default:
        return 'Moderate investors balance risk and return with a diversified portfolio.';
    }
  }

  Widget _buildAssetAllocationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asset Allocation',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 24),
        AssetAllocationChartWidget(
          allocation: Map<String, double>.from(_planningData['allocation']),
          onAllocationChanged: (newAllocation) {
            setState(() {
              _planningData['allocation'] = newAllocation;
            });
          },
        ),
        const SizedBox(height: 24),
        SipCalculatorWidget(
          targetAmount: _planningData['targetAmount'],
          timeline: _planningData['timeline'],
          allocation: Map<String, double>.from(_planningData['allocation']),
        ),
      ],
    );
  }

  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review Your Plan',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 24),
        PortfolioSummaryWidget(
          planningData: _planningData,
          userProfile: _userProfile,
        ),
        if (_aiRecommendation.isNotEmpty) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    Text(
                      'AI Recommendation',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_aiRecommendation),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _currentStep--;
                  });
                },
                child: const Text('Back'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep < 3) {
                  setState(() {
                    _currentStep++;
                  });
                  if (_currentStep == 3) {
                    _getAIRecommendation();
                  }
                } else {
                  _savePlan();
                }
              },
              child: Text(_currentStep < 3 ? 'Next' : 'Save Plan'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _savePlan() async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Portfolio plan saved successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving plan: $e')),
      );
    }
  }
}
