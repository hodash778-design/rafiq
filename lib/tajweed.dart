import 'lang.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'main.dart';
import 'more.dart';

const rules = {
  'h': (0xFF999999, 'همزة الوصل'), 's': (0xFF999999, 'حرف ساكن لا يُنطق'), 'l': (0xFF999999, 'لام شمسية'),
  'n': (0xFF537FFF, 'مد طبيعي'), 'p': (0xFF4050FF, 'مد جائز'), 'm': (0xFF000EBC, 'مد لازم'), 'o': (0xFF2144C1, 'مد واجب'),
  'q': (0xFFDD0008, 'قلقلة'), 'c': (0xFFD500B7, 'إخفاء شفوي'), 'f': (0xFF9400A8, 'إخفاء'), 'w': (0xFF58B800, 'إدغام شفوي'),
  'i': (0xFF26BFFD, 'إقلاب'), 'a': (0xFF169777, 'إدغام بغنة'), 'u': (0xFF169200, 'إدغام بلا غنة'),
  'd': (0xFFA1A1A1, 'إدغام متجانسين'), 'b': (0xFFA1A1A1, 'إدغام متقاربين'), 'g': (0xFFFF7E1E, 'غنة'),
};

List<TextSpan> colored(String text) {
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in RegExp(r'\[([a-z])(?::\d+)?\[([^\]]*)\]').allMatches(text)) {
    spans.add(TextSpan(text: text.substring(last, m.start)));
    final rule = rules[m[1]];
    spans.add(TextSpan(text: m[2], style: rule == null ? null : TextStyle(color: Color(rule.$1))));
    last = m.end;
  }
  spans.add(TextSpan(text: text.substring(last)));
  return spans;
}

Future<List> surah(int n) async {
  final saved = prefs.getString('tj_$n');
  if (saved != null) return jsonDecode(saved) as List;
  final c = HttpClient();
  try {
    final r = await (await c.getUrl(Uri.parse('https://api.alquran.cloud/v1/surah/$n/quran-tajweed'))).close();
    if (r.statusCode != 200) throw Exception('http');
    final ayahs = jsonDecode(await r.transform(utf8.decoder).join())['data']['ayahs'] as List;
    final list = [for (final a in ayahs) a['text']];
    await prefs.setString('tj_$n', jsonEncode(list));
    return list;
  } finally {
    c.close();
  }
}

class Tajweed extends StatelessWidget {
  const Tajweed({super.key});
  @override
  Widget build(BuildContext context) => page(
      'التجويد',
      loaded('quran', (q) => ListView(children: [
            ExpansionTile(title: Text(tl('دليل الألوان')), children: [
              for (final r in rules.values) ListTile(dense: true, leading: Icon(Icons.circle, color: Color(r.$1)), title: Text(r.$2))
            ]),
            for (var i = 0; i < q.length; i++)
              ListTile(title: Text('سورة ${q[i]['name']}'), onTap: () => open(context, TajweedSurah(i + 1, q[i]['name']))),
          ])));
}

class TajweedSurah extends StatelessWidget {
  final int number;
  final String name;
  const TajweedSurah(this.number, this.name, {super.key});
  @override
  Widget build(BuildContext context) => page(
      'سورة $name',
      FutureBuilder(
          future: surah(number),
          builder: (_, s) {
            if (s.hasError) return Center(child: Text(tl('اتصل بالإنترنت لفتح السورة أول مرة')));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: s.data!.length,
                itemBuilder: (context, i) => Text.rich(
                    TextSpan(children: [...colored(s.data![i]), TextSpan(text: ' ﴿${i + 1}﴾')]),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 26, height: 2.3)));
          }));
}
