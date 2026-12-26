import 'dart:async';
import 'package:flutter/material.dart';
import 'azkar.dart';
import 'main.dart';
import 'more.dart';

String grade(String r) => r.contains('البخاري') || RegExp(r'(^|[^ل])مسلم').hasMatch(r)
    ? 'ورد في صحيح البخاري أو مسلم'
    : 'درجة الحديث: لم تُراجع';

class FavButton extends StatefulWidget {
  final String text;
  const FavButton(this.text, {super.key});
  @override
  State<FavButton> createState() => _FavState();
}

class _FavState extends State<FavButton> {
  @override
  Widget build(BuildContext context) {
    final list = prefs.getStringList('fav') ?? [];
    final on = list.contains(widget.text);
    return IconButton(
        icon: Icon(on ? Icons.favorite : Icons.favorite_border),
        onPressed: () async {
          on ? list.remove(widget.text) : list.add(widget.text);
          await prefs.setStringList('fav', list);
          if (mounted) setState(() {});
        });
  }
}

class Favorites extends StatelessWidget {
  const Favorites({super.key});
  @override
  Widget build(BuildContext context) {
    final list = prefs.getStringList('fav') ?? [];
    return page(
        'المفضلة',
        list.isEmpty
            ? const Center(child: Text('اضغط القلب بجانب أي ذكر أو حديث'))
            : ListView(padding: const EdgeInsets.all(12), children: [
                for (final x in list)
                  Card(
                      key: ValueKey(x),
                      child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(children: [SelectableText(x), FavButton(x)])))
              ]));
  }
}

class AfterPrayer extends StatelessWidget {
  const AfterPrayer({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: asset('azkars'),
      builder: (_, s) => s.hasData
          ? ZekrPage('أذكار بعد الصلاة', flatten(s.data['الأذكار بعد السلام من الصلاة']).toList())
          : page('أذكار بعد الصلاة', const Center(child: CircularProgressIndicator())));
}

class Mushaf extends StatefulWidget {
  final String? wird;
  const Mushaf({super.key, this.wird});
  @override
  State<Mushaf> createState() => _MushafState();
}

class _MushafState extends State<Mushaf> {
  String get key => widget.wird == null ? 'page' : 'w_${widget.wird}';
  late int current = prefs.getInt(key) ?? 0;
  final scroll = <int, ScrollController>{};
  Timer? timer;
  double speed = 1;
  void auto() {
    if (timer != null) {
      timer!.cancel();
      timer = null;
    } else {
      timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
        final c = scroll[current];
        if (c != null && c.hasClients && c.offset < c.position.maxScrollExtent) c.jumpTo(c.offset + speed);
      });
    }
    setState(() {});
  }

  late final controller = PageController(initialPage: current);
  final data = Future.wait([asset('quran'), asset('pages')]);
  @override
  void dispose() {
    timer?.cancel();
    for (final c in scroll.values) {
      c.dispose();
    }
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: data,
      builder: (_, s) {
        if (!s.hasData) return page('المصحف', const Center(child: CircularProgressIndicator()));
        final quran = s.data![0] as List;
        final starts = s.data![1]['p'] as List, juz = s.data![1]['j'] as List;
        final marks = prefs.getStringList('marks') ?? [];
        final marked = marks.contains('$current');
        return Scaffold(
          appBar: AppBar(title: Text('صفحة ${current + 1}'), actions: [
            PopupMenuButton<int>(
                icon: const Icon(Icons.format_list_numbered),
                tooltip: 'الأجزاء',
                onSelected: controller.jumpToPage,
                itemBuilder: (_) => [for (var j = 0; j < juz.length; j++) PopupMenuItem(value: juz[j] as int, child: Text('الجزء ${j + 1}'))]),
            IconButton(
                icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
                onPressed: () async {
                  marked ? marks.remove('$current') : marks.add('$current');
                  await prefs.setStringList('marks', marks);
                  setState(() {});
                }),
            PopupMenuButton<int>(
                icon: const Icon(Icons.bookmarks),
                enabled: marks.isNotEmpty,
                onSelected: controller.jumpToPage,
                itemBuilder: (_) => [for (final m in marks) PopupMenuItem(value: int.parse(m), child: Text('صفحة ${int.parse(m) + 1}'))]),
          ]),
          bottomNavigationBar: SafeArea(
              child: Row(children: [
            IconButton(icon: Icon(timer == null ? Icons.keyboard_double_arrow_down : Icons.pause), onPressed: auto),
            Expanded(child: Slider(min: 0.3, max: 4, value: speed, onChanged: (v) => setState(() => speed = v))),
          ])),
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: PageView.builder(
                controller: controller,
                itemCount: starts.length,
                onPageChanged: (p) {
                  prefs.setInt(key, p);
                  setState(() => current = p);
                },
                itemBuilder: (_, p) {
                  var c = starts[p][0] as int, v = starts[p][1] as int;
                  final end = p + 1 < starts.length ? starts[p + 1] : [115, 1];
                  final blocks = <Widget>[];
                  var text = StringBuffer();
                  void flush() {
                    if (text.isEmpty) return;
                    blocks.add(Text(text.toString(), textAlign: TextAlign.justify, style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 23, height: 2.2)));
                    text = StringBuffer();
                  }

                  while (c < end[0] || (c == end[0] && v < end[1])) {
                    final verses = quran[c - 1]['verses'] as List;
                    if (v == 1) {
                      flush();
                      blocks.add(Card(child: Center(child: Text('سورة ${quran[c - 1]['name']}', style: const TextStyle(fontSize: 22)))));
                      if (c != 1 && c != 9) {
                        blocks.add(const Text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 22)));
                      }
                    }
                    text.write('${verses[v - 1]['text']} ﴿$v﴾ ');
                    if (++v > verses.length) {
                      c++;
                      v = 1;
                    }
                  }
                  flush();
                  return SingleChildScrollView(controller: scroll.putIfAbsent(p, ScrollController.new), padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks));
                }),
          ),
        );
      });
}
