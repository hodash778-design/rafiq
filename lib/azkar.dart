import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'library.dart';

Iterable<Map> flatten(dynamic x) sync* {
  if (x is List) {
    for (final e in x) {
      yield* flatten(e);
    }
  } else if (x is Map && x['category'] != 'stop' && '${x['zekr'] ?? ''}'.isNotEmpty) {
    yield x;
  }
}

class AzkarList extends StatelessWidget {
  const AzkarList({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الأذكار')),
        body: FutureBuilder<String>(
          future: rootBundle.loadString('assets/azkars.json'),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final data = jsonDecode(snap.data!) as Map<String, dynamic>;
            return ListView(children: [
              for (final e in data.entries)
                ListTile(
                  title: Text(e.key),
                  onTap: () => open(context, ZekrPage(e.key, flatten(e.value).toList())),
                ),
            ]);
          },
        ),
      );
}

class ZekrPage extends StatefulWidget {
  final String title;
  final List<Map> items;
  const ZekrPage(this.title, this.items, {super.key});
  @override
  State<ZekrPage> createState() => _ZekrPageState();
}

class _ZekrPageState extends State<ZekrPage> {
  late final left = [
    for (final z in widget.items) int.tryParse('${z['count']}') ?? 1
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: left.length,
          itemBuilder: (_, i) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text('${widget.items[i]['zekr']}',
                    style: const TextStyle(fontSize: 20, height: 2)),
                Text('${widget.items[i]['reference'] ?? ''}'),
                Text(grade('${widget.items[i]['reference'] ?? ''}'), style: const TextStyle(color: Color(0xFFC9A23F))),
                FavButton('${widget.items[i]['zekr']}'),
                FilledButton(
                  onPressed: left[i] > 0 ? () => setState(() => left[i]--) : null,
                  child: Text(left[i] > 0 ? 'المتبقي ${left[i]}' : 'تم'),
                ),
              ]),
            ),
          ),
        ),
      );
}
