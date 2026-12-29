import 'package:flutter/material.dart';
import 'dart:math';

class SipCalculatorWidget extends StatelessWidget {
  final double targetAmount;
  final int timeline;
  final Map<String, double> allocation;

  const SipCalculatorWidget({
    Key? key,
    required this.targetAmount,
    required this.timeline,
    required this.allocation,
  }) : super(key: key);

  double _calculateExpectedReturn() {
    final returns = {
      'equity': 0.12,
      'debt': 0.07,
      'gold': 0.08,
      'liquid': 0.05,
    };

    double weightedReturn = 0;
    allocation.forEach((asset, percentage) {
      weightedReturn += (returns[asset] ?? 0.07) * (percentage / 100);
    });

    return weightedReturn;
  }

  double _calculateMonthlySip() {
    if (targetAmount <= 0 || timeline <= 0) return 0;

    final annualReturn = _calculateExpectedReturn();
    final monthlyReturn = annualReturn / 12;
    final months = timeline * 12;

    final futureValue = targetAmount;
    final monthlySip =
        futureValue * monthlyReturn / (pow(1 + monthlyReturn, months) - 1);

    return monthlySip;
  }

  @override
  Widget build(BuildContext context) {
    final monthlySip = _calculateMonthlySip();
    final totalInvestment = monthlySip * timeline * 12;
    final expectedReturns = targetAmount - totalInvestment;
    final expectedReturnRate = _calculateExpectedReturn() * 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SIP Calculator',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _buildCalculationRow(
            context,
            'Monthly SIP Required',
            '₹${monthlySip.toStringAsFixed(0)}',
            Colors.blue,
          ),
          const Divider(height: 24),
          _buildCalculationRow(
            context,
            'Expected Return',
            '${expectedReturnRate.toStringAsFixed(1)}% p.a.',
            Colors.green,
          ),
          const Divider(height: 24),
          _buildCalculationRow(
            context,
            'Total Investment',
            '₹${totalInvestment.toStringAsFixed(0)}',
            Colors.orange,
          ),
          const Divider(height: 24),
          _buildCalculationRow(
            context,
            'Expected Wealth',
            '₹${targetAmount.toStringAsFixed(0)}',
            Colors.purple,
          ),
          const Divider(height: 24),
          _buildCalculationRow(
            context,
            'Estimated Returns',
            '₹${expectedReturns.toStringAsFixed(0)}',
            Colors.teal,
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationRow(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }
}
