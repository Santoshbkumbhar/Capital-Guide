import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class InvestmentDonutChartWidget extends StatefulWidget {
  final List<Map<String, dynamic>> allocations;
  final Function(Map<String, dynamic>) onSegmentTap;

  const InvestmentDonutChartWidget({
    Key? key,
    required this.allocations,
    required this.onSegmentTap,
  }) : super(key: key);

  @override
  State<InvestmentDonutChartWidget> createState() =>
      _InvestmentDonutChartWidgetState();
}

class _InvestmentDonutChartWidgetState extends State<InvestmentDonutChartWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  int touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getInvestmentColor(String type) {
    switch (type.toLowerCase()) {
      case 'nifty50':
        return const Color(0xFF1B5E20);
      case 'mutual funds':
        return const Color(0xFF1565C0);
      case 'ppf/nps':
        return const Color(0xFFF57C00);
      case 'gold mcx':
        return const Color(0xFFFFB300);
      case 'liquid funds':
        return const Color(0xFF388E3C);
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 35.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            Text(
              'Investment Allocation',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        return Semantics(
                          label:
                              "Investment allocation donut chart showing percentage distribution across different investment instruments",
                          child: PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback:
                                    (FlTouchEvent event, pieTouchResponse) {
                                  setState(() {
                                    if (!event.isInterestedForInteractions ||
                                        pieTouchResponse == null ||
                                        pieTouchResponse.touchedSection ==
                                            null) {
                                      touchedIndex = -1;
                                      return;
                                    }
                                    touchedIndex = pieTouchResponse
                                        .touchedSection!.touchedSectionIndex;
                                    if (touchedIndex >= 0 &&
                                        touchedIndex <
                                            widget.allocations.length) {
                                      widget.onSegmentTap(
                                          widget.allocations[touchedIndex]);
                                    }
                                  });
                                },
                              ),
                              borderData: FlBorderData(show: false),
                              sectionsSpace: 2,
                              centerSpaceRadius: 8.w,
                              sections: widget.allocations
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final index = entry.key;
                                final allocation = entry.value;
                                final isTouched = index == touchedIndex;
                                final fontSize = isTouched ? 12.sp : 10.sp;
                                final radius = isTouched ? 12.w : 10.w;
                                final percentage =
                                    (allocation['percentage'] as double) *
                                        _animation.value;

                                return PieChartSectionData(
                                  color: _getInvestmentColor(
                                      allocation['type'] as String),
                                  value: percentage,
                                  title: '${percentage.toStringAsFixed(1)}%',
                                  radius: radius,
                                  titleStyle: TextStyle(
                                    fontSize: fontSize,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: widget.allocations.map((allocation) {
                        return Container(
                          margin: EdgeInsets.symmetric(vertical: 0.5.h),
                          child: Row(
                            children: [
                              Container(
                                width: 3.w,
                                height: 3.w,
                                decoration: BoxDecoration(
                                  color: _getInvestmentColor(
                                      allocation['type'] as String),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  allocation['type'] as String,
                                  style: AppTheme.lightTheme.textTheme.bodySmall
                                      ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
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
          ],
        ),
      ),
    );
  }
}
