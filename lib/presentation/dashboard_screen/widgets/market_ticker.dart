import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class MarketTicker extends StatelessWidget {
  final List<Map<String, dynamic>> marketData;

  const MarketTicker({
    Key? key,
    required this.marketData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (marketData.isEmpty) {
      return Container(
        height: 8.h,
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          'No market data available',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Container(
      height: 8.h,
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Marquee(
        text: _buildTickerText(),
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        scrollAxis: Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.center,
        blankSpace: 20.0,
        velocity: 50.0,
        pauseAfterRound: const Duration(seconds: 1),
        startPadding: 10.0,
        accelerationDuration: const Duration(seconds: 1),
        accelerationCurve: Curves.linear,
        decelerationDuration: const Duration(milliseconds: 500),
        decelerationCurve: Curves.easeOut,
      ),
    );
  }

  String _buildTickerText() {
    return marketData.map((data) {
      final String name = (data['name'] ?? data['symbol'] ?? '').toString();
      final double price = _toDouble(data['price']) ?? 0.0;
      final double change = _toDouble(data['change']) ?? _toDouble(data['changePercent']) ?? 0.0;
      final double changePercent = _toDouble(data['changePercent']) ?? 0.0;
      final bool isPositive = change >= 0;

      final String changeText = isPositive
          ? '+₹${change.toStringAsFixed(2)} (+${changePercent.toStringAsFixed(2)}%)'
          : '-₹${change.abs().toStringAsFixed(2)} (${changePercent.toStringAsFixed(2)}%)';

      return '$name: ₹${price.toStringAsFixed(2)} $changeText';
    }).join('    •    ');
  }

  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}
