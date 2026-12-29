import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

class Quotes extends StatefulWidget {
  const Quotes({super.key});
  @override
  State<Quotes> createState() => _QuotesState();
}

class _QuotesState extends State<Quotes> {
  String query = '';
  late Future<Map> request = fetchIndices();
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('NSE indices'), actions: [
        IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => request = fetchIndices()))
      ]),
      body: FutureBuilder<Map>(
          future: request,
          builder: (context, s) {
            if (s.connectionState != ConnectionState.done)
              return const Center(child: CircularProgressIndicator());
            if (s.hasError)
              return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('NSE feed unavailable. No sample prices shown.'),
                TextButton(
                    onPressed: () => setState(() => request = fetchIndices()),
                    child: const Text('Retry')),
                TextButton(
                    onPressed: () => launchUrl(Uri.parse(
                        'https://www.nseindia.com/market-data/live-market-indices')),
                    child: const Text('Open NSE'))
              ]));
            final rows = (s.data!['rows'] as List)
                .where(
                    (e) => e['index'].toString().toLowerCase().contains(query))
                .toList();
            return Column(children: [
              ListTile(
                  title: Text("NSE • ${s.data!['time']} IST"),
                  subtitle:
                      const Text('Latest published snapshot • may be delayed')),
              Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                      decoration:
                          const InputDecoration(labelText: 'Search indices'),
                      onChanged: (v) =>
                          setState(() => query = v.trim().toLowerCase()))),
              if (rows.isEmpty) const Text('No matching indices'),
              Expanded(
                  child: ListView.builder(
                      itemCount: rows.length,
                      itemBuilder: (_, i) {
                        final e = rows[i];
                        final num change = e['percentChange'];
                        return ListTile(
                            title: Text(e['index']),
                            subtitle: Text(e['last'].toString()),
                            trailing: Text('${change > 0 ? "+" : ""}$change%',
                                style: TextStyle(
                                    color: change < 0
                                        ? Colors.red.shade800
                                        : Colors.teal.shade800)));
                      }))
            ]);
          }));
}

Future<Map> fetchIndices() async {
  final data = (await Dio()
          .get('https://www.nseindia.com/api/allIndices')
          .timeout(const Duration(seconds: 15)))
      .data;
  if (data is! Map || data['timestamp'] is! String || data['data'] is! List)
    throw const FormatException();
  final rows = (data['data'] as List)
      .whereType<Map>()
      .where((e) =>
          e['last'] is num && e['percentChange'] is num && e['index'] is String)
      .toList();
  if (rows.isEmpty) throw const FormatException();
  return {'time': data['timestamp'], 'rows': rows};
}
