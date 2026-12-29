import 'package:flutter/material.dart';

class MarketIndicesWidget extends StatelessWidget {
  final List<dynamic> indices;

  const MarketIndicesWidget({
    super.key,
    required this.indices,
  });

  @override
  Widget build(BuildContext context) {
    if (indices.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: indices.length,
        itemBuilder: (context, index) {
          final indexData = indices[index];
          // Removed unused local variable

          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  indexData['name'] ?? '',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _formatDouble(indexData['value']),
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Icon(
                      _isPositive(indexData['changePercent'])
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      size: 16,
                      color: _isPositive(indexData['changePercent'])
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_formatDouble(indexData['changePercent'])}%',
                      style: TextStyle(
                        color: _isPositive(indexData['changePercent'])
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDouble(dynamic v) {
    final n = _toDouble(v);
    return n == null ? 'N/A' : n.toStringAsFixed(2);
  }

  bool _isPositive(dynamic v) {
    final n = _toDouble(v) ?? 0;
    return n >= 0;
  }

  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}
