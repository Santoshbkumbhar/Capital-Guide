import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TechnicalIndicatorsWidget extends StatelessWidget {
  final String stockSymbol;

  const TechnicalIndicatorsWidget({
    Key? key,
    required this.stockSymbol,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Mock technical indicator data
    final Map<String, dynamic> indicators = {
      "rsi": {"value": 67.5, "signal": "Overbought"},
      "sma20": {"value": 2420.30, "signal": "Above"},
      "sma50": {"value": 2380.75, "signal": "Above"},
      "ema12": {"value": 2445.60, "signal": "Above"},
      "volume": {"value": 1.2, "signal": "High"},
      "macd": {"value": 12.5, "signal": "Bullish"},
    };

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Technical Indicators',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: () => _showIndicatorExplanation(context),
                child: CustomIconWidget(
                  iconName: 'help_outline',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildIndicatorRow(
            'RSI (14)',
            '${(indicators["rsi"]!["value"] as double).toStringAsFixed(1)}',
            indicators["rsi"]!["signal"] as String,
            _getRSIColor((indicators["rsi"]!["value"] as double)),
            'trending_up',
          ),
          SizedBox(height: 2.h),
          _buildIndicatorRow(
            'SMA (20)',
            '₹${(indicators["sma20"]!["value"] as double).toStringAsFixed(2)}',
            indicators["sma20"]!["signal"] as String,
            AppTheme.lightTheme.colorScheme.tertiary,
            'show_chart',
          ),
          SizedBox(height: 2.h),
          _buildIndicatorRow(
            'SMA (50)',
            '₹${(indicators["sma50"]!["value"] as double).toStringAsFixed(2)}',
            indicators["sma50"]!["signal"] as String,
            AppTheme.lightTheme.colorScheme.tertiary,
            'timeline',
          ),
          SizedBox(height: 2.h),
          _buildIndicatorRow(
            'EMA (12)',
            '₹${(indicators["ema12"]!["value"] as double).toStringAsFixed(2)}',
            indicators["ema12"]!["signal"] as String,
            AppTheme.lightTheme.primaryColor,
            'insights',
          ),
          SizedBox(height: 2.h),
          _buildIndicatorRow(
            'Volume',
            '${(indicators["volume"]!["value"] as double).toStringAsFixed(1)}M',
            indicators["volume"]!["signal"] as String,
            AppTheme.lightTheme.colorScheme.secondary,
            'bar_chart',
          ),
          SizedBox(height: 2.h),
          _buildIndicatorRow(
            'MACD',
            '${(indicators["macd"]!["value"] as double).toStringAsFixed(1)}',
            indicators["macd"]!["signal"] as String,
            AppTheme.lightTheme.colorScheme.tertiary,
            'waterfall_chart',
          ),
          SizedBox(height: 3.h),
          _buildOverallSignal(),
        ],
      ),
    );
  }

  Widget _buildIndicatorRow(
      String name, String value, String signal, Color color, String iconName) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: iconName,
                color: color,
                size: 5.w,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value,
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              signal,
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallSignal() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            AppTheme.lightTheme.colorScheme.tertiary.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.tertiary
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'trending_up',
                    color: AppTheme.lightTheme.colorScheme.tertiary,
                    size: 6.w,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall Signal',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      'Moderately Bullish',
                      style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.lightTheme.colorScheme.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.tertiary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '75%',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onTertiary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'Technical indicators suggest a bullish bias with RSI approaching overbought levels. Price is trading above key moving averages with strong volume support.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRSIColor(double rsi) {
    if (rsi >= 70) {
      return AppTheme.lightTheme.colorScheme.error; // Overbought
    } else if (rsi <= 30) {
      return AppTheme.lightTheme.colorScheme.tertiary; // Oversold
    } else {
      return AppTheme.lightTheme.colorScheme.secondary; // Neutral
    }
  }

  void _showIndicatorExplanation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Technical Indicators Explained',
                      style:
                          AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    _buildIndicatorExplanation(
                      'RSI (Relative Strength Index)',
                      'Measures overbought/oversold conditions. Values above 70 indicate overbought, below 30 indicate oversold.',
                      'trending_up',
                    ),
                    SizedBox(height: 2.h),
                    _buildIndicatorExplanation(
                      'SMA (Simple Moving Average)',
                      'Average price over a specific period. Price above SMA indicates uptrend, below indicates downtrend.',
                      'show_chart',
                    ),
                    SizedBox(height: 2.h),
                    _buildIndicatorExplanation(
                      'EMA (Exponential Moving Average)',
                      'Gives more weight to recent prices. More responsive to price changes than SMA.',
                      'insights',
                    ),
                    SizedBox(height: 2.h),
                    _buildIndicatorExplanation(
                      'Volume',
                      'Number of shares traded. High volume confirms price movements and indicates strong interest.',
                      'bar_chart',
                    ),
                    SizedBox(height: 2.h),
                    _buildIndicatorExplanation(
                      'MACD',
                      'Moving Average Convergence Divergence. Shows relationship between two moving averages to identify momentum changes.',
                      'waterfall_chart',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorExplanation(
      String title, String description, String iconName) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10.w,
          height: 10.w,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: CustomIconWidget(
              iconName: iconName,
              color: AppTheme.lightTheme.primaryColor,
              size: 5.w,
            ),
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                description,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
