import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class StockSearchWidget extends StatefulWidget {
  final Function(String) onStockSelected;
  final String? selectedStock;

  const StockSearchWidget({
    Key? key,
    required this.onStockSelected,
    this.selectedStock,
  }) : super(key: key);

  @override
  State<StockSearchWidget> createState() => _StockSearchWidgetState();
}

class _StockSearchWidgetState extends State<StockSearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showSuggestions = false;
  List<Map<String, dynamic>> _filteredStocks = [];

  final List<Map<String, dynamic>> _indianStocks = [
    {
      "symbol": "RELIANCE",
      "name": "Reliance Industries Ltd",
      "exchange": "NSE"
    },
    {"symbol": "TCS", "name": "Tata Consultancy Services", "exchange": "NSE"},
    {"symbol": "HDFCBANK", "name": "HDFC Bank Ltd", "exchange": "NSE"},
    {"symbol": "INFY", "name": "Infosys Ltd", "exchange": "NSE"},
    {
      "symbol": "HINDUNILVR",
      "name": "Hindustan Unilever Ltd",
      "exchange": "NSE"
    },
    {"symbol": "ICICIBANK", "name": "ICICI Bank Ltd", "exchange": "NSE"},
    {"symbol": "KOTAKBANK", "name": "Kotak Mahindra Bank", "exchange": "NSE"},
    {"symbol": "BHARTIARTL", "name": "Bharti Airtel Ltd", "exchange": "NSE"},
    {"symbol": "ITC", "name": "ITC Ltd", "exchange": "NSE"},
    {"symbol": "SBIN", "name": "State Bank of India", "exchange": "NSE"},
    {"symbol": "LT", "name": "Larsen & Toubro Ltd", "exchange": "NSE"},
    {"symbol": "ASIANPAINT", "name": "Asian Paints Ltd", "exchange": "NSE"},
    {"symbol": "MARUTI", "name": "Maruti Suzuki India Ltd", "exchange": "NSE"},
    {"symbol": "HCLTECH", "name": "HCL Technologies Ltd", "exchange": "NSE"},
    {"symbol": "AXISBANK", "name": "Axis Bank Ltd", "exchange": "NSE"},
    {"symbol": "SUNPHARMA", "name": "Sun Pharmaceutical", "exchange": "NSE"},
    {"symbol": "ADANIENT", "name": "Adani Enterprises", "exchange": "NSE"},
    {"symbol": "TATASTEEL", "name": "Tata Steel Ltd", "exchange": "NSE"},
    {"symbol": "ULTRACEMCO", "name": "UltraTech Cement", "exchange": "NSE"},
    {"symbol": "NTPC", "name": "NTPC Ltd", "exchange": "NSE"},
    {"symbol": "POWERGRID", "name": "Power Grid Corp", "exchange": "NSE"},
    {"symbol": "HDFCLIFE", "name": "HDFC Life Insurance", "exchange": "NSE"},
    {"symbol": "INDUSINDBK", "name": "IndusInd Bank", "exchange": "NSE"},
    {"symbol": "M&M", "name": "Mahindra & Mahindra", "exchange": "NSE"},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.selectedStock != null) {
      _searchController.text = widget.selectedStock!;
    }
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        setState(() {
          _showSuggestions = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _filterStocks(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredStocks = [];
        _showSuggestions = false;
      });
      return;
    }

    final filtered = _indianStocks
        .where((stock) {
          final symbol = (stock["symbol"] as String).toLowerCase();
          final name = (stock["name"] as String).toLowerCase();
          final searchQuery = query.toLowerCase();
          return symbol.contains(searchQuery) || name.contains(searchQuery);
        })
        .take(5)
        .toList();

    setState(() {
      _filteredStocks = filtered;
      _showSuggestions = filtered.isNotEmpty;
    });
  }

  void _selectStock(String symbol) {
    setState(() {
      _searchController.text = symbol;
      _showSuggestions = false;
    });
    _focusNode.unfocus();
    widget.onStockSelected(symbol);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppTheme.lightTheme.shadowColor,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            onChanged: _filterStocks,
            decoration: InputDecoration(
              hintText: 'Search stocks (e.g., RELIANCE, TCS)',
              hintStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'search',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 5.w,
                ),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          _filteredStocks = [];
                          _showSuggestions = false;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.all(3.w),
                        child: CustomIconWidget(
                          iconName: 'clear',
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 5.w,
                        ),
                      ),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 2.h,
              ),
            ),
            style: AppTheme.lightTheme.textTheme.bodyLarge,
          ),
        ),
        if (_showSuggestions)
          Container(
            margin: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lightTheme.shadowColor,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredStocks.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: AppTheme.lightTheme.dividerColor,
              ),
              itemBuilder: (context, index) {
                final stock = _filteredStocks[index];
                return ListTile(
                  onTap: () => _selectStock(stock["symbol"] as String),
                  leading: Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.primaryColor
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        (stock["symbol"] as String).substring(0, 2),
                        style:
                            AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.lightTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    stock["symbol"] as String,
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    stock["name"] as String,
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      stock["exchange"] as String,
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
