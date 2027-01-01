import 'lang.dart';
import 'games.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'plus.dart';

Iterable<String> _texts(dynamic x) sync* {
  if (x is String) {
    if (x.length > 60) yield x;
  } else if (x is List) {
    for (final e in x) {
      yield* _texts(e);
    }
  } else if (x is Map) {
    for (final e in x.values) {
      yield* _texts(e);
    }
  }
}

/// بحث في كتب الحديث الموجودة داخل التطبيق، مع ذكر الكتاب
class HadithSearch extends StatefulWidget {
  final String start;
  const HadithSearch([this.start = '', Key? key]) : super(key: key);
  @override
  State<HadithSearch> createState() => _HadithSearchState();
}

class _HadithSearchState extends State<HadithSearch> {
  late final field = TextEditingController(text: widget.start.trim());
  List<(String, String)> all = [];
  late String q = widget.start.trim();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    for (final (file, book) in const [('nawawi', 'الأربعون النووية'), ('riyad', 'رياض الصالحين')]) {
      final data = jsonDecode(await rootBundle.loadString('assets/$file.json'));
      all.addAll([for (final t in _texts(data)) (t, book)]);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final found = q.length < 3 ? const <(String, String)>[] : all.where((e) => bare(e.$1).contains(bare(q))).take(50).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('البحث في الأحاديث', 'Search Hadith'))),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        TextField(controller: field, decoration: InputDecoration(labelText: tl('اكتب كلمة من الحديث')), onChanged: (v) => setState(() => q = v.trim())),
        if (q.length >= 3 && found.isEmpty) Text(tl('لا توجد نتيجة بهذه الكلمات')),
        for (final (text, book) in found) Card(child: ListTile(title: SelectableText(text), subtitle: Text(book))),
      ]),
    );
  }
}
