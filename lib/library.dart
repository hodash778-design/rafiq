import 'lang.dart';
import 'searchable.dart';
import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'v14.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'azkar.dart';
import 'main.dart';
import 'more.dart';

String grade(String r) => r.contains('البخاري') || RegExp(r'(^|[^ل])مسلم').hasMatch(r)
    ? 'ورد في صحيح البخاري أو مسلم'
    : '';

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
            ? Center(child: Text(tl('اضغط القلب بجانب أي ذكر أو حديث')))
            : Searchable((match) => ListView(padding: const EdgeInsets.all(12), children: [
                for (final x in list)
                  if (match(x))
                  Card(
                      key: ValueKey(x),
                      child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(children: [SelectableText(x), FavButton(x)])))
              ])));
  }
}

class AfterPrayer extends StatelessWidget {
  const AfterPrayer({super.key});
  static const items = [
    ('أَسْتَغْفِرُ اللَّهَ', 3, 'رواه مسلم'),
    ('اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ', 1, 'رواه مسلم'),
    ('لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ', 1, 'رواه البخاري ومسلم'),
    ('سُبْحَانَ اللَّهِ', 33, 'رواه مسلم'),
    ('الْحَمْدُ لِلَّهِ', 33, 'رواه مسلم'),
    ('اللَّهُ أَكْبَرُ', 33, 'رواه مسلم'),
    ('لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ (تمام المائة)', 1, 'رواه مسلم'),
    ('آية الكرسي (البقرة 255)', 1, 'رواه النسائي في الكبرى، وصححه الألباني'),
    ('سورة الإخلاص والفلق والناس (ثلاثًا بعد الفجر والمغرب)', 1, 'رواه أبو داود، وصححه الألباني'),
  ];
  @override
  Widget build(BuildContext context) => ZekrPage('أذكار بعد الصلاة', [for (final (z, n, r) in items) {'zekr': z, 'count': '$n', 'reference': r}]);
}

class Mushaf extends StatefulWidget {
  final String? wird;
  const Mushaf({super.key, this.wird});
  @override
  State<Mushaf> createState() => _MushafState();
}

class _MushafState extends State<Mushaf> {
  String get store => widget.wird == null ? 'page' : 'w_${widget.wird}';
  late int start = prefs.getInt(store) ?? 0;
  late int current = start;
  final keys = <int, GlobalKey>{};
  ScrollController scroll = ScrollController();
  Timer? timer;
  double speed = prefs.getDouble('speed') ?? 1;
  bool auto = false;
  bool full = false; // صفحة كاملة للقطة الشاشة
  PageController? pages;
  int? pagesStart;
  PageController pageFor(int p) {
    if (pagesStart != p || pages == null) {
      pagesStart = p;
      pages = PageController(initialPage: p);
    }
    return pages!;
  }
  final data = Future.wait([asset('quran'), asset('pages')]);

  void stop() {
    timer?.cancel();
    timer = null;
    WakelockPlus.disable();
  }

  void toggle() {
    if (timer != null) {
      stop();
    } else {
      WakelockPlus.enable();
      timer = Timer.periodic(const Duration(milliseconds: 40), (_) {
        if (scroll.hasClients) scroll.jumpTo(scroll.offset + speed * .7);
        track();
      });
    }
    setState(() {});
  }

  void track() {
    for (final p in keys.keys.toList()..sort()) {
      final box = keys[p]!.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset(0, box.size.height)).dy > 180) {
        if (p != current) {
          prefs.setInt(store, p);
          setState(() => current = p);
        }
        return;
      }
    }
  }

  void jump(int p) => setState(() {
        start = current = p;
        keys.clear();
        scroll = ScrollController();
        prefs.setInt(store, p);
      });

  @override
  void dispose() {
    stop();
    scroll.dispose();
    super.dispose();
  }

  Widget sheet(List quran, List starts, int p) {
    final style = prefs.getInt('mstyle') ?? 0;
    final ink = style == 3 ? const Color(0xFFF0E4C0) : Colors.black;
    var c = starts[p][0] as int, v = starts[p][1] as int;
    final end = p + 1 < starts.length ? starts[p + 1] : [115, 1];
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(children: spans), textAlign: TextAlign.justify, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 23, height: 2.2, color: ink)));
      spans = [];
    }

    while (c < end[0] || (c == end[0] && v < end[1])) {
      final verses = quran[c - 1]['verses'] as List;
      if (v == 1) {
        flush();
        blocks.add(Text('سورة ${quran[c - 1]['name']}', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 24, color: ink)));
        if (c != 1 && c != 9) {
          blocks.add(Text(tl('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 22, color: ink)));
        }
      }
      final sn = c, an = v;
      spans.add(TextSpan(text: '${verses[v - 1]['text']} ﴿$v﴾ ', recognizer: LongPressGestureRecognizer()..onLongPress = () => ayahSheet(context, sn, an)));
      if (++v > verses.length) {
        c++;
        v = 1;
      }
    }
    flush();
    blocks.add(Text('${p + 1}', textAlign: TextAlign.center, style: TextStyle(color: ink.withValues(alpha: .6))));
    return CustomPaint(key: keys.putIfAbsent(p, GlobalKey.new), foregroundPainter: PageFrame(style), child: Container(color: mushafStyles[style].$2, constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - 110), padding: const EdgeInsets.fromLTRB(24, 26, 24, 26), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks)));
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
          appBar: full ? null : AppBar(title: Text('صفحة ${current + 1}'), actions: [
            IconButton(icon: const Icon(Icons.auto_stories), tooltip: 'شكل المصحف', onPressed: () {
          final n = ((prefs.getInt('mstyle') ?? 0) + 1) % 4;
          setState(() => prefs.setInt('mstyle', n));
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mushafStyles[n].$1), duration: const Duration(seconds: 1)));
        }),
        IconButton(icon: const Icon(Icons.fullscreen), tooltip: tl('صفحة كاملة'), onPressed: () => setState(() => full = true)),
            PopupMenuButton<int>(
                icon: const Icon(Icons.menu_book),
                tooltip: tl('السور'),
                onSelected: (n) {
                  var p = 0;
                  for (var i = 0; i < starts.length; i++) {
                    final s = starts[i][0] as int, v = starts[i][1] as int;
                    if (s < n || (s == n && v <= 1)) p = i;
                  }
                  stop();
                  auto = false;
                  jump(p);
                },
                itemBuilder: (_) => [for (var i = 0; i < quran.length; i++) PopupMenuItem(value: i + 1, child: Text('${i + 1}. سورة ${quran[i]['name']}'))]),
            PopupMenuButton<int>(
                icon: const Icon(Icons.format_list_numbered),
                onSelected: jump,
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
                onSelected: jump,
                itemBuilder: (_) => [for (final m in marks) PopupMenuItem(value: int.parse(m), child: Text('صفحة ${int.parse(m) + 1}'))]),
          ]),
          floatingActionButton: auto || full ? null : FloatingActionButton.small(onPressed: () { setState(() { pages = null; auto = true; start = current; keys.clear(); scroll = ScrollController(); }); toggle(); }, child: const Icon(Icons.keyboard_double_arrow_down)),
          bottomNavigationBar: !auto ? null : SafeArea(
              child: SizedBox(height: 64, child: Row(children: [
            IconButton(iconSize: 38, icon: Icon(timer == null ? Icons.play_circle : Icons.pause_circle), onPressed: toggle),
            Expanded(
                child: Slider(
                    min: 0.3,
                    max: 4,
                    value: speed,
                    onChanged: (v) {
                      prefs.setDouble('speed', v);
                      setState(() => speed = v);
                    })),
            IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() { stop(); auto = false; start = current; })),
          ]))),
          body: Directionality(
              textDirection: TextDirection.rtl,
              child: auto
                  ? ListView.builder(controller: scroll, itemCount: starts.length - start, itemBuilder: (_, i) => sheet(quran, starts, start + i))
                  : PageView.builder(
                      key: ValueKey(start),
                      controller: pageFor(start),
                      itemCount: starts.length,
                      onPageChanged: (p) {
                        prefs.setInt(store, p);
                        setState(() => current = p);
                      },
                      itemBuilder: (_, p) => !full
                          ? SingleChildScrollView(child: sheet(quran, starts, p))
                          : GestureDetector(
                              onTap: () => setState(() => full = false),
                              child: Container(
                                  color: const Color(0xFFFFFDF5),
                                  child: SafeArea(
                                      child: Center(
                                          child: FittedBox(
                                              child: SizedBox(width: MediaQuery.of(context).size.width * 1.15, child: sheet(quran, starts, p))))))))),
        );
      });
}

const mushafStyles = [('مصحف المدينة', Color(0xFFFFF9E8)), ('الطبعة الأميرية', Color(0xFFF1E2BC)), ('المصحف المذهّب', Color(0xFFFFFDF6)), ('المصحف الليلي', Color(0xFF111A17))];

class PageFrame extends CustomPainter {
  final int style;
  const PageFrame(this.style);
  @override
  void paint(Canvas c, Size s) {
    void line(double d, Color color, double w) => c.drawRect((Offset.zero & s).deflate(d), Paint()..style = PaintingStyle.stroke..strokeWidth = w..color = color);
    const gold = Color(0xFFC9A227), green = Color(0xFF1F7A55), navy = Color(0xFF173A6A);
    if (style == 0) {
      line(8, green, 7); line(3, gold, 1.5); line(14, gold, 1.5);
    } else if (style == 1) {
      line(6, Colors.black87, 3.5); line(12, Colors.black87, 1); line(16, Colors.black45, .5);
    } else if (style == 2) {
      line(9, navy, 12); line(2, gold, 2); line(16, gold, 2);
      final p = Paint()..color = gold;
      for (var x = 9.0; x < s.width; x += 22) { c.drawCircle(Offset(x, 9), 3, p); c.drawCircle(Offset(x, s.height - 9), 3, p); }
      for (var y = 31.0; y < s.height - 20; y += 22) { c.drawCircle(Offset(9, y), 3, p); c.drawCircle(Offset(s.width - 9, y), 3, p); }
    } else {
      line(8, gold, 1.5); line(13, gold.withValues(alpha: .4), .8);
    }
  }

  @override
  bool shouldRepaint(PageFrame old) => old.style != style;
}
