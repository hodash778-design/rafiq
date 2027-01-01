import 'lang.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';
import 'autoscroll.dart';
import 'plus.dart';

class SurahList extends StatefulWidget {
  const SurahList({super.key});
  @override
  State<SurahList> createState() => _SurahListState();
}

class _SurahListState extends State<SurahList> {
  String q = '';
  final data = rootBundle.loadString('assets/quran.json').then((s) => jsonDecode(s) as List);
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tl('القرآن الكريم'))),
        body: FutureBuilder<List>(
          future: data,
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text(tl('تعذر تحميل المصحف')));
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final all = snap.data!;
            final last = prefs.getInt('last');
            void go(int i) {
              prefs.setInt('last', i);
              open(context, SurahPage(all[i]));
              setState(() {});
            }
            final shown = [for (var i = 0; i < all.length; i++) if (bare('${all[i]['name']}').contains(bare(q))) i];
            return Column(children: [
              TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), labelText: tl('ابحث عن سورة')), onChanged: (v) => setState(() => q = v.trim())),
              if (last != null)
                TextButton(
                    onPressed: () => go(last),
                    child: Text('متابعة: سورة ${all[last]['name']}')),
              Expanded(
                child: ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, n) {
                    final i = shown[n];
                    return ListTile(
                    leading: Text('${i + 1}'),
                    title: Text('سورة ${all[i]['name']}'),
                    subtitle: Text('${(all[i]['verses'] as List).length} آية • ${all[i]['type'] == 'meccan' ? 'مكية' : 'مدنية'}'),
                    onTap: () => go(i),
                    );
                  },
                ),
              ),
            ]);
          },
        ),
      );
}

class SurahPage extends StatelessWidget {
  final dynamic surah;
  const SurahPage(this.surah, {super.key});
  @override
  Widget build(BuildContext context) {
    final verses = surah['verses'] as List;
    final id = surah['id'] as int;
    return AutoScrollPage(
      'سورة ${surah['name']}',
      (scroll) => SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          if (id != 1 && id != 9)
            Text(tl('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'),
                style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 24)),
          FutureBuilder<List?>(
            future: translation(),
            builder: (context, snap) => Column(children: [
              for (var i = 0; i < verses.length; i++) ...[
                SelectableText('${verses[i]['text']} ﴿${verses[i]['id']}﴾',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 26, height: 2.2)),
                if (snap.data != null)
                  Text('${snap.data![id - 1]['verses'][i]['translation']}',
                      textDirection: ['ur', 'tf'].contains(prefs.getString('lang')) ? TextDirection.rtl : TextDirection.ltr),
              ]
            ]),
          ),
        ]),
      ),
    );
  }
}

Future<List?> translation() async {
  final l = prefs.getString('lang') ?? 'ar';
  if (l == 'ar') return null;
  return jsonDecode(await rootBundle.loadString('assets/quran_$l.json')) as List;
}
