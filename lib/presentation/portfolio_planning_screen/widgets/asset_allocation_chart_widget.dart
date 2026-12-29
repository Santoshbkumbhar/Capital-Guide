import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AssetAllocationChartWidget extends StatelessWidget {
  final Map<String, double> allocation;
  final Function(Map<String, double>) onAllocationChanged;

  const AssetAllocationChartWidget({
    Key? key,
    required this.allocation,
    required this.onAllocationChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sections: _buildChartSections(),
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(height: 24),
        ..._buildAllocationSliders(context),
      ],
    );
  }

  List<PieChartSectionData> _buildChartSections() {
    final colors = {
      'equity': Colors.blue,
      'debt': Colors.green,
      'gold': Colors.amber,
      'liquid': Colors.purple,
    };

    return allocation.entries.map((entry) {
      return PieChartSectionData(
        value: entry.value,
        title: '${entry.value.toStringAsFixed(0)}%',
        color: colors[entry.key]!,
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<Widget> _buildAllocationSliders(BuildContext context) {
    final assets = {
      'equity': {'name': 'Equity', 'color': Colors.blue},
      'debt': {'name': 'Debt', 'color': Colors.green},
      'gold': {'name': 'Gold', 'color': Colors.amber},
      'liquid': {'name': 'Liquid Funds', 'color': Colors.purple},
    };

    return assets.entries.map((entry) {
      final key = entry.key;
      final value = allocation[key]!;
      final assetData = entry.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: assetData['color'] as Color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    assetData['name'] as String,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
              Text(
                '${value.toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 20,
            activeColor: assetData['color'] as Color,
            onChanged: (newValue) {
              final newAllocation = Map<String, double>.from(allocation);
              newAllocation[key] = newValue;

              final total = newAllocation.values.reduce((a, b) => a + b);
              if (total <= 100) {
                onAllocationChanged(newAllocation);
              }
            },
          ),
          const SizedBox(height: 8),
        ],
      );
    }).toList();
  }
}
