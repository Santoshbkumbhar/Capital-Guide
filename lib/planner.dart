import 'explanation.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

const fields = [
  'Goal name',
  'Monthly take-home income',
  'Monthly expenses excluding EMIs',
  'Monthly loan payments',
  'Emergency savings',
  'Goal amount',
  'Already saved toward goal',
  'Duration in months',
  'Emergency reserve months'
];
const risks = ['Low', 'Moderate', 'High'];
String cash(num n) =>
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)
        .format(n);

class Assessment extends StatefulWidget {
  final List<String>? initial;
  final Future<void> Function(List<String>) save;
  const Assessment(this.save, {super.key, this.initial});
  @override
  State<Assessment> createState() => _AssessmentState();
}

class _AssessmentState extends State<Assessment> {
  final form = GlobalKey<FormState>();
  late final values = widget.initial?.toList() ??
      ['', '', '', '0', '0', '', '0', '', '3', 'Low'];
  bool busy = false;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Your money profile')),
      body: Form(
          key: form,
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                        'Enter whole rupees. Keep emergency savings separate from goal savings. Use 0 if none.'),
                    for (int i = 0; i < fields.length; i++)
                      Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: TextFormField(
                              key: ValueKey('input$i'),
                              initialValue: values[i],
                              onChanged: (v) => values[i] = v.trim(),
                              keyboardType: i == 0
                                  ? TextInputType.text
                                  : TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                  labelText: fields[i],
                                  border: const OutlineInputBorder()),
                              validator: (v) {
                                if (i == 0)
                                  return values[i].isEmpty ||
                                          values[i].length > 60
                                      ? 'Enter 1–60 characters'
                                      : null;
                                final n = int.tryParse(values[i]) ?? -1;
                                final low = i == 5 || i == 7 ? 1 : 0,
                                    high = i == 7
                                        ? 600
                                        : i == 8
                                            ? 24
                                            : 999999999;
                                return n < low || n > high
                                    ? 'Enter a whole number from $low to $high'
                                    : null;
                              })),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                        initialValue: values.last,
                        decoration:
                            const InputDecoration(labelText: 'Risk tolerance'),
                        items: [
                          for (final risk in risks)
                            DropdownMenuItem(value: risk, child: Text(risk))
                        ],
                        onChanged: (v) => values[9] = v!),
                    const SizedBox(height: 20),
                    FilledButton(
                        onPressed: busy
                            ? null
                            : () async {
                                if (!form.currentState!.validate()) return;
                                setState(() => busy = true);
                                try {
                                  await widget.save(values);
                                } catch (_) {
                                  if (mounted)
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Unable to save. Please retry.')));
                                } finally {
                                  if (mounted) setState(() => busy = false);
                                }
                              },
                        child: const Text('Build my plan'))
                  ]))));
}

Map<String, String> evaluate(List<String> v) {
  int n(int i) => int.parse(v[i]);
  final costs = n(2) + n(3),
      free = n(1) - costs,
      buffer = max(0, costs * n(8) - n(4)),
      gap = max(0, n(5) - n(6)),
      months = n(7);
  final required = ((buffer + gap) / months).ceil();
  final risk = v.last;
  final advice = <String, String>{};
  advice['Monthly balance • ${cash(free)}'] =
      '${cash(n(1))} income − ${cash(n(2))} spending − ${cash(n(3))} loan payments.';
  if (free <= 0)
    advice['Prioritise cash flow'] = free < 0
        ? 'Reduce outflows or add income by ${cash(-free)} per month to break even before committing new savings.'
        : 'All income is committed. Review discretionary expenses before starting new contributions.';
  advice['Emergency reserve'] =
      '${v[8]} months × ${cash(costs)} costs, less ${cash(n(4))} saved. ' +
          (n(8) == 0
              ? 'No protection included in this scenario.'
              : buffer == 0
                  ? 'Target covered.'
                  : 'Gap: ${cash(buffer)}.' +
                      (free > 0
                          ? ' Save ${cash(min(free, buffer))} toward this first this month.'
                          : ''));
  advice['${v.first} • $months months'] = gap == 0
      ? 'Goal funded. Keep this money separate.'
      : '${cash(n(5))} target less ${cash(n(6))} saved leaves ${cash(gap)}. The goal alone needs ${cash((gap / months).ceil())} per month.';
  if (gap + buffer > 0) {
    advice['Monthly action'] = required <= free
        ? 'Set aside ${cash(required)} per month for the reserve and goal combined. Fill the reserve first. This leaves ${cash(free - required)} monthly.'
        : 'To cover both targets you need ${cash(required)} monthly. Improve monthly cash flow by ${cash(required - free)}.' +
            (free > 0
                ? ' Or extend the deadline to ${((gap + buffer) / free).ceil()} months at the current pace.'
                : '');
  }
  advice['$risk risk tolerance'] = free <= 0 || buffer > 0 || n(8) == 0
      ? 'Review liquidity and your emergency cushion before taking investment risk.'
      : risk == 'Low' || months <= 36
          ? 'Prioritise stability and access. Check withdrawal terms against your deadline.'
          : risk == 'Moderate'
              ? 'Compare diversified options, fees and potential losses. Keep near-term spending separate.'
              : 'Consider how a downturn would affect your deadline. Diversify and reassess exposure as the date approaches.';
  return advice;
}

class PlanView extends StatelessWidget {
  final List<String> values;
  final VoidCallback edit, logout;
  final bool cloud;
  const PlanView(this.values, this.edit, this.logout, this.cloud, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Capital Guide'), actions: [
        TextButton(onPressed: logout, child: const Text('Sign out'))
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Your financial plan',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const Text('Budget calculations • optional AI review'),
        Wrap(spacing: 8, children: [
          FilledButton(onPressed: edit, child: const Text('Edit profile')),
          OutlinedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/live-market-screen'),
              child: const Text('NSE market'))
        ]),
        Explanation(values, cloud),
        for (final e in evaluate(values).entries)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.key,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 17)),
                        const SizedBox(height: 8),
                        Text(e.value)
                      ]))),
        const Text(
            'Estimates assume steady income, zero growth and no inflation. Reserve-first planning and the 36-month threshold are app assumptions. Educational use only.'),
        
        for (final link in {
          'SEBI • Budgeting and goals': 'moneymatters-budandfinangoal.html',
          'SEBI • Risk and horizon': 'early_investing_impt.html'
        }.entries)
          TextButton(
              onPressed: () async {
                await launchUrl(
                    Uri.https('investor.sebi.gov.in', '/${link.value}'));
              },
              child: Text(link.key)),
        OutlinedButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/finance-chatbot-screen'),
            child: const Text('Finance chat • offline')),
        OutlinedButton(
            onPressed: () =>
                Navigator.pushNamed(context, '/portfolio-planning-screen'),
            child: const Text('Portfolio planning • example data')),
      ]));
}

