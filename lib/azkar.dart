import 'lang.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

// عدد التكرار المكتوب داخل نص الذكر
int repeats(String zekr, int count) {
  if (count > 1) return count;
  final t = zekr.replaceAll(RegExp('[\u064B-\u065F\u0670]'), '');
  if (t.contains('ثلاثا وثلاثين')) return 33;
  if (t.contains('مائة مرة') || t.contains('مئة مرة')) return 100;
  if (t.contains('عشر مرات')) return 10;
  if (t.contains('سبع مرات')) return 7;
  if (t.contains('ثلاث مرات') || t.contains('(ثلاثا') || t.contains('[ثلاثا')) return 3;
  return 1;
}

int weight(String name) {
  const first = ['الصباح', 'المساء', 'النوم', 'الاستيقاظ'];
  final i = first.indexWhere(name.contains);
  return i < 0 ? first.length : i;
}

class AzkarList extends StatefulWidget {
  const AzkarList({super.key});
  @override
  State<AzkarList> createState() => _AzkarListState();
}

class _AzkarListState extends State<AzkarList> {
  final data = rootBundle.loadString('assets/azkars.json').then((s) => jsonDecode(s) as Map<String, dynamic>);
  String q = '';
  String plain(String s) => s.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640 ]'), '').replaceAll(RegExp('[أإآ]'), 'ا');
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tl('الأذكار'))),
        body: FutureBuilder<Map<String, dynamic>>(
          future: data,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final list = snap.data!.entries.where((e) => plain(e.key).contains(plain(q))).toList()
              ..sort((a, b) => weight(a.key).compareTo(weight(b.key)));
            return Column(children: [
              TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), labelText: tl('ابحث في الأذكار')), onChanged: (v) => setState(() => q = v)),
              Expanded(
                  child: ListView(children: [
                for (final e in list) Card(child: ListTile(title: Text(e.key), onTap: () => open(context, ZekrPage(e.key, flatten(e.value).toList())))),
              ])),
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
    for (final z in widget.items) repeats('${z['zekr']}', int.tryParse('${z['count']}') ?? 1)
  ];
  void count(int i, BuildContext card) {
    if (left[i] == 0) return;
    HapticFeedback.lightImpact();
    setState(() => left[i]--);
    if (left[i] > 0 || i == left.length - 1) return;
    // انتهى العدد: انزل تلقائيًا إلى الذكر التالي
    final box = card.findRenderObject() as RenderBox;
    final position = Scrollable.of(card).position;
    final next = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset + box.size.height;
    position.animateTo(next.clamp(0.0, position.maxScrollExtent), duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: left.length,
          itemBuilder: (_, i) => Builder(builder: (card) => Card(
            child: InkWell(
              onTap: () => count(i, card),
              child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text('${widget.items[i]['zekr']}',
                    style: const TextStyle(fontSize: 20, height: 2)),
                Text('${widget.items[i]['reference'] ?? ''}'),
                Text(grade('${widget.items[i]['reference'] ?? ''}'), style: const TextStyle(color: Color(0xFFC9A23F))),
                FavButton('${widget.items[i]['zekr']}'),
                FilledButton(
                  onPressed: left[i] > 0 ? () => count(i, card) : null,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  child: Text(left[i] > 0 ? 'المتبقي ${left[i]}' : 'تم'),
                ),
              ]),
            )),
          )),
        ),
      );
}
