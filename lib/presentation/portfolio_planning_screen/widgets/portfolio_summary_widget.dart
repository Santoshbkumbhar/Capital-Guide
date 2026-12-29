import 'package:flutter/material.dart';

class PortfolioSummaryWidget extends StatelessWidget {
  final Map<String, dynamic> planningData;
  final Map<String, dynamic>? userProfile;

  const PortfolioSummaryWidget({
    Key? key,
    required this.planningData,
    this.userProfile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryItem(
            context,
            'Financial Goal',
            planningData['goal'] ?? 'Not Selected',
            Icons.flag,
          ),
          const Divider(height: 24),
          _buildSummaryItem(
            context,
            'Target Amount',
            '₹${planningData['targetAmount'].toStringAsFixed(0)}',
            Icons.currency_rupee,
          ),
          const Divider(height: 24),
          _buildSummaryItem(
            context,
            'Timeline',
            '${planningData['timeline']} years',
            Icons.calendar_today,
          ),
          const Divider(height: 24),
          _buildSummaryItem(
            context,
            'Risk Profile',
            userProfile?['risk_profile']?.toString().toUpperCase() ??
                'MODERATE',
            Icons.speed,
          ),
          const Divider(height: 24),
          Text(
            'Asset Allocation',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          ..._buildAllocationList(context),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).primaryColor,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildAllocationList(BuildContext context) {
    final allocation = planningData['allocation'] as Map<String, dynamic>;
    final colors = {
      'equity': Colors.blue,
      'debt': Colors.green,
      'gold': Colors.amber,
      'liquid': Colors.purple,
    };

    return allocation.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: colors[entry.key],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                entry.key.toUpperCase(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Text(
              '${entry.value.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
