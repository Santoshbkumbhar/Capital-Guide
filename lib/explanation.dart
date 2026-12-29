import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'quotes.dart';

String optionFor(List<String> v) {
  int n(int i) => int.parse(v[i]);
  final costs = n(2) + n(3), free = n(1) - costs;
  if (free <= 0) return 'Stabilise cash flow first';
  if (n(8) == 0 || n(4) < costs * n(8)) return 'Build accessible savings first';
  if (n(6) >= n(5)) return 'Preserve the funded goal';
  if (free * n(7) < n(5) - n(6)) return 'Adjust the deadline or savings first';
  if (v.last == 'Low' || n(7) < 60) return 'Compare bank recurring deposits';
  return 'Compare a broad equity index fund with deposits';
}

class Explanation extends StatefulWidget {
  final List<String> values;
  final bool cloud;
  const Explanation(this.values, this.cloud, {super.key});
  @override
  State<Explanation> createState() => _ExplanationState();
}

class _ExplanationState extends State<Explanation> {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const key = String.fromEnvironment('SUPABASE_ANON_KEY');
  static SupabaseClient? guest;
  String answer = '';
  bool loading = false, fetching = true;
  Map<String, dynamic>? quote;
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() {
      fetching = true;
      quote = null;
      answer = '';
    });
    try {
      final data = await fetchIndices();
      final row =
          (data['rows'] as List).firstWhere((r) => r['index'] == 'NIFTY 50');
      quote = {
        'time': data['time'],
        'level': row['last'],
        'change': row['percentChange']
      };
    } catch (_) {
      quote = null;
    }
    if (mounted) setState(() => fetching = false);
  }

  Future<void> request() async {
    setState(() => loading = true);
    try {
      final client = widget.cloud
          ? Supabase.instance.client
          : (guest ??= SupabaseClient(url, key));
      if (!widget.cloud && client.auth.currentSession == null)
        await client.auth
            .signInAnonymously()
            .timeout(const Duration(seconds: 15));
      final result = await client.functions.invoke('explain-plan', body: {
        'profile': [
          ...widget.values.sublist(1, 9).map(int.parse),
          widget.values.last
        ],
        'market': quote
      }).timeout(const Duration(seconds: 55));
      answer = result.data['text'] as String;
    } catch (_) {
      answer =
          'AI request failed. Check your connection, anonymous access and deployed function. The comparison above remains available.';
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.values;
    int n(int i) => int.parse(v[i]);
    final free = n(1) - n(2) - n(3), gap = max(0, n(5) - n(6)), months = n(7);
    final need = (gap / months).ceil();
    final fmt =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final equity = optionFor(v).startsWith('Compare a broad');
    final q = quote;
    final move = (q?['change'] as num?) ?? 0;
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Investment comparison',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  Text(optionFor(v),
                      style: const TextStyle(
                          color: Colors.teal,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  Text(
                      '${v.last} risk • $months months • ${fmt.format(free)} monthly balance. The goal alone needs ${fmt.format(need)}/month without returns.'),
                  const SizedBox(height: 10),
                  Text(equity
                      ? 'A broad index fund can spread company risk over your longer horizon. Compare expense ratios, tracking error and exit loads. Use only money whose withdrawal date can move.'
                      : 'Keep essential money accessible. For a fixed deadline compare a recurring deposit for monthly savings with a fixed deposit for money already saved. Check maturity, post-tax interest and early withdrawal penalties.'),
                  Text(equity
                      ? 'A bank deposit is the alternative for any portion due on a fixed date. Check the bank’s insurance eligibility and maturity date.'
                      : 'Equity funds can lose value when you need the money. Avoid relying on gains to close a savings gap.'),
                  const Text(
                      'Five years is an illustrative screening threshold. Review costly debt before investing.'),
                  const Divider(),
                  if (fetching)
                    const LinearProgressIndicator()
                  else if (q == null)
                    const Text('NSE unavailable • no market data used.')
                  else ...[
                    Text(
                        "NIFTY 50   ${q['level']}   ${move >= 0 ? '+' : ''}$move%\nNSE • ${q['time']} IST • may be delayed"),
                    Text(
                        'An illustrative ₹10,000 tracking this move would change by ${fmt.format(move * 100)} before costs. A single session cannot predict your return.'),
                  ],
                  Text(
                      'Stress test: a hypothetical 20% fall on an all-equity balance of ${fmt.format(n(5))} would leave a ${fmt.format(n(5) * .2)} gap at withdrawal.'),
                  TextButton(
                      onPressed: loading || fetching ? null : refresh,
                      child: const Text('Refresh market snapshot')),
                  const Divider(),
                  const Text('Optional AI review',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  if (url.isEmpty || key.isEmpty)
                    const Text(
                        'AI not configured. The comparison above uses rules and calculations.')
                  else ...[
                    const Text(
                        'Send financial figures, risk, duration and the displayed NSE snapshot to Supabase and OpenAI. Name and goal label are excluded. AI can make mistakes.'),
                    FilledButton(
                        onPressed: loading || fetching ? null : request,
                        child: Text(loading
                            ? 'Reviewing…'
                            : 'Send and compare with AI')),
                    if (answer.isNotEmpty) SelectableText(answer)
                  ]
                ])));
  }
}
