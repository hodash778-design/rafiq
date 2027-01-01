import 'lang.dart';
import 'wallpapers.dart';
import 'package:flutter/services.dart';
import 'cards.dart';
import 'fun.dart';
import 'searchable.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'dart:ui' as dui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'main.dart';
import 'more.dart';
import 'plus.dart';
import 'pro.dart';
import 'prophets.dart';
import 'practice.dart';
import 'v14.dart';

const quranStyle = TextStyle(fontFamily: 'AmiriQuran', fontSize: 24, height: 2.2);

Widget link(BuildContext c, String title, IconData icon, Widget to) =>
    Card(child: ListTile(leading: Icon(icon), title: Text(title, style: const TextStyle(fontSize: 18)), onTap: () => open(c, to)));

// ===== الحفظ: إخفاء الآيات ومراجعة متباعدة =====
const gaps = [1, 3, 7, 14, 30];

class Hifz extends StatefulWidget {
  const Hifz({super.key});
  @override
  State<Hifz> createState() => _HifzState();
}

class _HifzState extends State<Hifz> {
  @override
  Widget build(BuildContext context) => page(
      'حفظ القرآن',
      loaded('quran', (q) {
        final now = DateTime.now().millisecondsSinceEpoch;
        return ListView(children: [
          for (var i = 0; i < q.length; i++)
            ListTile(
                title: Text('سورة ${q[i]['name']}'),
                subtitle: prefs.getInt('due_${i + 1}') == null
                    ? null
                    : Text(prefs.getInt('due_${i + 1}')! <= now ? 'حان وقت المراجعة' : 'محفوظة'),
                onTap: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => Memorize(i + 1, q[i])));
                  setState(() {});
                })
        ]);
      }));
}

class Memorize extends StatefulWidget {
  final int number;
  final dynamic surah;
  const Memorize(this.number, this.surah, {super.key});
  @override
  State<Memorize> createState() => _MemorizeState();
}

class _MemorizeState extends State<Memorize> {
  final shown = <int>{};
  @override
  Widget build(BuildContext context) {
    final verses = widget.surah['verses'] as List;
    return page(
        'اضغط الآية لتظهر',
        ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: verses.length + 1,
            itemBuilder: (_, i) {
              if (i == verses.length) {
                return FilledButton(
                    onPressed: () async {
                      final level = prefs.getInt('lvl_${widget.number}') ?? 0;
                      await prefs.setInt('lvl_${widget.number}', level + 1);
                      await prefs.setInt('due_${widget.number}', DateTime.now().add(Duration(days: gaps[level < 4 ? level : 4])).millisecondsSinceEpoch);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Text(tl('حفظتها، ذكّرني بالمراجعة')));
              }
              final text = '${verses[i]['text']}';
              return Card(
                  child: InkWell(
                      onTap: () => setState(() => shown.contains(i) ? shown.remove(i) : shown.add(i)),
                      child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [Text(shown.contains(i) ? '$text ﴿${i + 1}﴾' : '${text.split(' ').first} ……… ﴿${i + 1}﴾', textAlign: TextAlign.center, style: quranStyle), TextButton.icon(icon: const Icon(Icons.mic), label: Text(tl('اسمع وسجّل وقارن')), onPressed: () => open(context, Practice(widget.number, i + 1, text)))]))));
            }));
  }
}

// ===== السيرة والتاريخ =====
const seerah = [
  ('عام الفيل (نحو 571م)', 'مولد النبي ﷺ بمكة، يتيم الأب.'),
  ('نحو 25 سنة من عمره', 'زواجه من خديجة رضي الله عنها.'),
  ('سن الأربعين', 'نزول الوحي في غار حراء: ﴿اقرأ باسم ربك﴾.'),
  ('السنة 3 من البعثة', 'الجهر بالدعوة.'),
  ('السنة 5 من البعثة', 'الهجرة الأولى إلى الحبشة.'),
  ('السنة 10 من البعثة', 'عام الحزن: وفاة أبي طالب وخديجة.'),
  ('قبل الهجرة', 'الإسراء والمعراج، وفرض الصلوات الخمس.'),
  ('1 هـ', 'الهجرة إلى المدينة وبناء المسجد والمؤاخاة.'),
  ('2 هـ', 'تحويل القبلة، وفرض صيام رمضان، وغزوة بدر.'),
  ('3 هـ', 'غزوة أحد.'),
  ('5 هـ', 'غزوة الأحزاب (الخندق).'),
  ('6 هـ', 'صلح الحديبية.'),
  ('7 هـ', 'فتح خيبر، ومراسلة الملوك.'),
  ('8 هـ', 'فتح مكة، وغزوة حنين.'),
  ('9 هـ', 'غزوة تبوك، وعام الوفود.'),
  ('10 هـ', 'حجة الوداع.'),
  ('11 هـ', 'وفاة النبي ﷺ بالمدينة.'),
];
const history = [
  ('11 – 40 هـ', 'الخلفاء الراشدون: أبو بكر، ثم عمر، ثم عثمان، ثم علي رضي الله عنهم.'),
  ('41 – 132 هـ', 'الدولة الأموية، وعاصمتها دمشق.'),
  ('132 – 656 هـ', 'الدولة العباسية، وعاصمتها بغداد.'),
  ('92 – 897 هـ', 'الأندلس، حتى سقوط غرناطة.'),
  ('583 هـ', 'صلاح الدين يستعيد بيت المقدس بعد حطين.'),
  ('658 هـ', 'معركة عين جالوت ووقف زحف المغول.'),
  ('857 هـ', 'فتح القسطنطينية على يد محمد الفاتح.'),
];
const companions = [
  ('العشرة المبشرون بالجنة', 'أبو بكر، وعمر، وعثمان، وعلي، وطلحة، والزبير، وعبد الرحمن بن عوف، وسعد بن أبي وقاص، وسعيد بن زيد، وأبو عبيدة بن الجراح رضي الله عنهم.'),
  ('أمهات المؤمنين', 'خديجة، وسودة، وعائشة، وحفصة، وزينب بنت خزيمة، وأم سلمة، وزينب بنت جحش، وجويرية، وأم حبيبة، وصفية، وميمونة رضي الله عنهن.'),
];

class History extends StatelessWidget {
  const History({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
      length: 3,
      child: Scaffold(
          appBar: AppBar(title: Text(tl('السيرة والتاريخ')), bottom: const TabBar(tabs: [Tab(text: 'السيرة'), Tab(text: 'التاريخ'), Tab(text: 'الصحابة')])),
          body: TabBarView(children: [
            for (final list in [seerah, history, companions])
              Searchable((match) => ListView(children: [for (final (a, b) in list) if (match('$a $b')) Card(child: ListTile(title: Text(a), subtitle: Text(b, style: const TextStyle(height: 1.8))))]))
          ])));
}

// ===== استوديو التصميم =====
class Studio extends StatefulWidget {
  const Studio({super.key});
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  static const colors = [Color(0xFF0A3D2E), Color(0xFF10254A), Color(0xFF4A1028), Color(0xFF2B2118), Color(0xFF000000)];
  final card = GlobalKey();
  bool logo = false, showSign = true;
  double logoSize = 28, logoOpacity = 1, custom = 1;
  Alignment logoAt = Alignment.bottomLeft;
  List<(String, Alignment, double)> stickers = const [];
  int? sel;
  final _undo = <Function>[], _redo = <Function>[];
  bool _restoring = false;
  double? get ratio => shape == 'مخصص' ? custom : shapes[shape];

  Object _state() => (text, bg, size, mode, grad, art, frame, ornament, shape, dim, shadow, photo, ink, align, sign, logo, logoSize, logoOpacity, logoAt, stickers, custom);

  Function _restorer() {
    final a = (text, bg, size, mode, grad, art, frame, ornament, shape, dim, shadow);
    final b = (photo, ink, align, sign, logo, logoSize, logoOpacity, logoAt, stickers, custom);
    return () {
      text = a.$1;
      bg = a.$2;
      size = a.$3;
      mode = a.$4;
      grad = a.$5;
      art = a.$6;
      frame = a.$7;
      ornament = a.$8;
      shape = a.$9;
      dim = a.$10;
      shadow = a.$11;
      photo = b.$1;
      ink = b.$2;
      align = b.$3;
      sign = b.$4;
      logo = b.$5;
      logoSize = b.$6;
      logoOpacity = b.$7;
      logoAt = b.$8;
      stickers = b.$9;
      custom = b.$10;
    };
  }

  // كل تغيير يُسجل للتراجع
  @override
  void setState(VoidCallback fn) {
    final before = _state();
    final restore = _restorer();
    super.setState(fn);
    if (!_restoring && before != _state()) {
      _undo.add(restore);
      if (_undo.length > 100) _undo.removeAt(0);
      _redo.clear();
    }
  }

  void _step(List<Function> from, List<Function> to) {
    if (from.isEmpty) return;
    to.add(_restorer());
    _restoring = true;
    setState(() => from.removeLast()());
    _restoring = false;
  }

  Future<void> background(String name) async {
    final data = await rootBundle.load('assets/ramadan/$name.jpg');
    if (mounted) setState(() { photo = data.buffer.asUint8List(); dim = .35; });
  }

  /// قالب تلقائي: خلفية وإطار ورمز متناسقة
  Future<void> design([String? words, String? picture]) async {
    final r = Random();
    const pictures = ['night', 'mosque', 'dawn', 'mushaf', 'taraweeh', 'street', 'scroll', 'eid', '1', '2', '3', '4'];
    if (words != null) setState(() => text = words);
    setState(() {
      frame = r.nextInt(frames.length);
      ornament = ornaments[r.nextInt(ornaments.length)];
      ink = null;
      shadow = true;
      mode = 0;
      art = r.nextInt(2);
    });
    await background(picture ?? pictures[r.nextInt(pictures.length)]);
  }

  /// أربعة تصاميم متناسقة للمناسبة تُشارك معًا
  Future<void> collection(String words) async {
    final dir = await getTemporaryDirectory();
    final files = <XFile>[];
    for (final (i, picture) in const ['street', 'night', 'dawn', 'mushaf'].indexed) {
      await design(words, picture);
      if (!mounted) return;
      await precacheImage(MemoryImage(photo!), context);
      await WidgetsBinding.instance.endOfFrame;
      final box = card.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final png = await (await box.toImage(pixelRatio: 3)).toByteData(format: dui.ImageByteFormat.png);
      final file = File('${dir.path}/rafiq_set_$i.png');
      await file.writeAsBytes(png!.buffer.asUint8List());
      files.add(XFile(file.path));
    }
    await Share.shareXFiles(files);
  }

  Future<void> preview() async {
    await unselect();
    final box = card.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final png = await (await box.toImage(pixelRatio: 3)).toByteData(format: dui.ImageByteFormat.png);
    if (!mounted) return;
    await showDialog(context: context, builder: (_) => Dialog.fullscreen(child: Stack(children: [
          Positioned.fill(child: InteractiveViewer(maxScale: 5, child: Image.memory(png!.buffer.asUint8List()))),
          const Positioned(top: 8, right: 8, child: CloseButton()),
        ])));
  }

  List<Widget> decorations() => [
        if (logo) Positioned.fill(child: Padding(padding: const EdgeInsets.all(14), child: Align(alignment: logoAt, child: Opacity(opacity: logoOpacity, child: Image.asset('assets/icon.png', width: logoSize))))),
        for (final (i, s) in stickers.indexed)
          Positioned.fill(
              child: Align(
                  alignment: s.$2,
                  child: GestureDetector(
                      onTap: () => setState(() => sel = i),
                      onPanStart: (_) => setState(() => sel = i),
                      onPanUpdate: (d) => setState(() => stickers = [...stickers]..[i] = (s.$1, Alignment((stickers[i].$2.x + d.delta.dx / 150).clamp(-1.0, 1.0), (stickers[i].$2.y + d.delta.dy / 150).clamp(-1.0, 1.0)), s.$3)),
                      child: Container(
                          decoration: BoxDecoration(border: Border.all(color: sel == i ? Colors.white : Colors.transparent)),
                          child: SizedBox(width: 64 * s.$3, height: 80 * s.$3, child: FittedBox(child: sticker(s.$1))))))),
      ];

  void resize(double by) {
    if (sel == null || sel! >= stickers.length) return;
    final s = stickers[sel!];
    setState(() => stickers = [...stickers]..[sel!] = (s.$1, s.$2, (s.$3 * by).clamp(.4, 3.0)));
  }

  Future<void> unselect() async {
    setState(() => sel = null);
    await WidgetsBinding.instance.endOfFrame;
  }

  Widget group(String title, IconData icon, List<Widget> c) => Card(child: Padding(padding: const EdgeInsets.all(8), child: Column(children: [
        Text(title),
        Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: c)
      ])));

  Widget texts(String title, IconData icon, List<String> list) => Card(child: ListTile(leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_left), onTap: () async {
        final v = await showModalBottomSheet<String>(context: context, builder: (d) => ListView(children: [
              for (final item in list) ListTile(title: Text(item, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'AmiriQuran', height: 2)), onTap: () => Navigator.pop(d, item))
            ]));
        if (v != null && mounted) setState(() => text = v);
      }));

  String text = 'رَبِّ زِدْنِي عِلْمًا\n[طه: 114]';
  Color bg = colors.first;
  double size = 28;
  int mode = 0;
  int grad = -1, art = 0, frame = 0;
  String ornament = '☪', shape = 'حر';
  double dim = .45;
  bool shadow = false;
  Uint8List? photo;
  Color? ink;
  TextAlign align = TextAlign.center;
  String sign = 'رفيق مسلم';
  static const ready = ['رَبِّ زِدْنِي عِلْمًا\n[طه: 114]', 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ\n[الرعد: 28]', 'إِنَّ مَعَ الْعُسْرِ يُسْرًا\n[الشرح: 6]', 'وَقُل رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا\n[الإسراء: 24]', 'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ\n[البقرة: 153]', 'وَرَحْمَتِي وَسِعَتْ كُلَّ شَيْءٍ\n[الأعراف: 156]', 'فَاذْكُرُونِي أَذْكُرْكُمْ\n[البقرة: 152]', 'لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ\n[الزمر: 53]', 'ادْعُونِي أَسْتَجِبْ لَكُمْ\n[غافر: 60]', 'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ\n[الحديد: 4]', 'لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ\n[إبراهيم: 7]', 'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ\n[البقرة: 185]'];

  Future<void> share() async {
    await unselect();
    final box = card.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: dui.ImageByteFormat.png);
    final file = File('${(await getTemporaryDirectory()).path}/rafiq_card.png');
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    await Share.shareXFiles([XFile(file.path)]);
  }

  @override
  Widget build(BuildContext context) => page(
      'استوديو الدعوة',
      Column(children: [
        SizedBox(height: MediaQuery.of(context).size.height * .38, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: MediaQuery.of(context).size.width - 32, child:
        RepaintBoundary(
            key: card,
            child: Stack(children: [Container(
                constraints: BoxConstraints(minHeight: ratio == null ? 0 : (MediaQuery.of(context).size.width - 32) / ratio!),
                alignment: ratio == null ? null : Alignment.center,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                    image: photo == null ? null : DecorationImage(image: MemoryImage(photo!), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: dim), BlendMode.darken)),
                    color: mode == 2 ? const Color(0xFFF7EFDA) : bg,
                    gradient: mode == 2 ? null : grad >= 0 ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: gradients[grad]) : mode == 1 ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bg, const Color(0xFF9C7A2B)]) : null,
                    border: frameBorder(frame),
                    borderRadius: mode == 3 ? const BorderRadius.vertical(top: Radius.circular(160), bottom: Radius.circular(18)) : BorderRadius.circular(24)),
                child: CustomPaint(painter: Art(art), child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(ornament, style: const TextStyle(color: Color(0xFFD4AF5A), fontSize: 34)),
                  Text(text, textAlign: align, style: TextStyle(fontFamily: 'AmiriQuran', color: ink ?? (mode == 2 && photo == null ? bg : Colors.white), fontSize: size, height: 2, shadows: shadow ? const [Shadow(color: Colors.black87, blurRadius: 8, offset: Offset(1, 2))] : null)),
                  if (showSign) Text(sign, style: const TextStyle(color: Color(0xFFD4AF5A), fontSize: 11)),
                  const SizedBox(width: double.infinity, height: 40),
                ]))), ...decorations()])))))),
        if (sel != null && sel! < stickers.length) Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(icon: const Icon(Icons.remove_circle), onPressed: () => resize(.85)),
          IconButton(icon: const Icon(Icons.add_circle), onPressed: () => resize(1.18)),
          FilledButton.icon(icon: const Icon(Icons.delete), label: const Text('حذف الملصق'), onPressed: () => setState(() { stickers = [...stickers]..removeAt(sel!); sel = null; })),
        ]),
        Wrap(alignment: WrapAlignment.center, children: [
          IconButton(icon: const Icon(Icons.undo), onPressed: () => _step(_undo, _redo)),
          IconButton(icon: const Icon(Icons.redo), onPressed: () => _step(_redo, _undo)),
          IconButton(icon: const Icon(Icons.zoom_in), onPressed: preview),
          ActionChip(label: const Text('تصميم تلقائي'), onPressed: design),
        ]),
        Expanded(child: DefaultTabController(length: 5, child: Column(children: [
const TabBar(isScrollable: true, tabs: [Tab(text: 'النص والقرآن'), Tab(text: 'الملصقات'), Tab(text: 'الخلفيات'), Tab(text: 'الشكل'), Tab(text: 'الخط')]),
Expanded(child: TabBarView(children: [
ListView(padding: const EdgeInsets.all(12), children: [
texts('الأذكار', Icons.auto_awesome, duas),
        texts('الآيات', Icons.menu_book, ready),
        texts('التهاني', Icons.celebration, greetings),
        Card(child: ListTile(leading: const Icon(Icons.star), title: Text(tl('آيات مقترحة')), trailing: const Icon(Icons.chevron_left), onTap: () async {
          final v = await pickVerse(context);
          if (v != null && mounted) setState(() => text = v);
        })),
        group('المناسبات', Icons.event, [
          for (final (name, words, picture) in occasions) ActionChip(label: Text(name), onPressed: () => design(words, picture)),
          for (final (name, words, _) in occasions) OutlinedButton(onPressed: () => collection(words), child: Text('مجموعة $name')),
        ]),
        OutlinedButton(
            onPressed: () async {
              final v = await ask(context, 'اكتب النص ومصدره');
              if (v != null) setState(() => text = v);
            },
            child: Text(tl('اكتب نصك'))),
        
]),
ListView(padding: const EdgeInsets.all(12), children: [
group('اضغط الملصق لتحديده، واسحبه لتحريكه', Icons.emoji_emotions, [
          for (final e in '🌙 🌛 🌜 ⭐ 🌟 ✨ 💫 🌠 🌌 🏮 🕯️ 🪔 🕌 🕋 📿 📖 🤲 🧎 🌴 🥛 🍵 ☕ 🍲 🥣 🍯 🍞 🥖 🌹 🌷 🌸 🌺 🌻 💐 🍃 🌿 🕊️ 🦋 🐪 🐫 🏜️ ⛰️ 🌅 🌄 🌃 ☀️ ☁️ 🌧️ ❄️ 🌈 💧 🔥 🎉 🎊 🎁 🎈 🍬 🍭 🧁 💚 💛 🤍 ❤️ 💜 ۞ ۩ ✦ ❖ ✿ ❀ ❁ ﷺ ﷻ ﷽'.split(' ')) TextButton(onPressed: () => setState(() => stickers = [...stickers, (e, Alignment.topCenter, 1.0)]), child: Text(e, style: const TextStyle(fontSize: 24))),
          for (final id in const ['d4', 'd0', 'd1', 'd2', 'd3']) IconButton(iconSize: 40, onPressed: () => setState(() => stickers = [...stickers, (id, Alignment.topCenter, 1.0)]), icon: SizedBox(width: 32, height: 40, child: FittedBox(child: sticker(id)))),
        ]),
        
]),
ListView(padding: const EdgeInsets.all(12), children: [
FilledButton.icon(icon: const Icon(Icons.wallpaper), label: const Text('الخلفيات'), onPressed: () async {
          final a = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const Wallpapers(pick: true)));
          if (a == null) return;
          final data = await rootBundle.load(a);
          if (mounted) setState(() { photo = data.buffer.asUint8List(); dim = .3; });
        }),
        if (photo != null) Slider(value: dim, max: .85, label: 'تعتيم الخلفية', onChanged: (v) => setState(() => dim = v)),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          ActionChip(avatar: const Icon(Icons.photo), label: Text(tl('خلفية من الموبايل')), onPressed: () async {
            final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200);
            if (f == null) return;
            final bytes = await f.readAsBytes();
            if (mounted) setState(() => photo = bytes);
          }),
          if (photo != null) ActionChip(label: Text(tl('إزالة الخلفية')), onPressed: () => setState(() => photo = null)),
        ]),
        
]),
ListView(padding: const EdgeInsets.all(12), children: [
group('الشكل والزخرفة', Icons.palette, [
          for (final o in ornaments) ChoiceChip(label: Text(o.isEmpty ? 'بلا رمز' : o), selected: ornament == o, onSelected: (_) => setState(() => ornament = o)),
          for (final (i, n) in patterns.indexed) ChoiceChip(label: Text(n), selected: art == i, onSelected: (_) => setState(() => art = i)),
          for (final (i, n) in frames.indexed) ChoiceChip(label: Text('إطار $n'), selected: frame == i, onSelected: (_) => setState(() => frame = i)),
          for (final (i, n) in const ['سادة', 'متدرج', 'فاتح', 'قبة'].indexed) ChoiceChip(label: Text(n), selected: mode == i, onSelected: (_) => setState(() => mode = i)),
          for (final (i, g) in gradients.indexed) IconButton(onPressed: () => setState(() => grad = i), icon: Container(width: 30, height: 30, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: g)))),
          for (final c in colors) IconButton(icon: Icon(Icons.circle, color: c, size: 34), onPressed: () => setState(() { bg = c; grad = -1; })),
        ]),
        group('المقاس', Icons.aspect_ratio, [
          for (final n in shapes.keys) ChoiceChip(label: Text(n), selected: shape == n, onSelected: (_) => setState(() => shape = n)),
          if (shape == 'مخصص') Slider(value: custom, min: .45, max: 2, onChanged: (v) => setState(() => custom = v)),
        ]),
        
]),
ListView(padding: const EdgeInsets.all(12), children: [
group('الخط والكتابة', Icons.text_fields, [
          FilterChip(label: Text(tl('ظل للنص')), selected: shadow, onSelected: (v) => setState(() => shadow = v)),
          for (final c in inks) IconButton(icon: Icon(Icons.format_color_text, color: c), onPressed: () => setState(() => ink = c)),
          for (final (icon, a) in const [(Icons.format_align_right, TextAlign.right), (Icons.format_align_center, TextAlign.center), (Icons.format_align_justify, TextAlign.justify)])
            IconButton(icon: Icon(icon), onPressed: () => setState(() => align = a)),
          Slider(min: 18, max: 44, value: size, onChanged: (v) => setState(() => size = v)),
          ActionChip(label: Text(tl('توقيعك')), onPressed: () async {
            final v = await cleanText(context, 'اكتب التوقيع');
            if (v != null && mounted) setState(() => sign = v);
          }),
          SwitchListTile(title: const Text('التوقيع (العلامة المائية)'), value: showSign, onChanged: (v) => setState(() => showSign = v)),
          SwitchListTile(title: const Text('شعار رفيق مسلم'), value: logo, onChanged: (v) => setState(() => logo = v)),
          if (logo) ...[
            Slider(value: logoSize, min: 16, max: 80, label: 'الحجم', onChanged: (v) => setState(() => logoSize = v)),
            Slider(value: logoOpacity, min: .2, label: 'الشفافية', onChanged: (v) => setState(() => logoOpacity = v)),
            for (final a in const [Alignment.topRight, Alignment.topLeft, Alignment.bottomRight, Alignment.bottomLeft, Alignment.bottomCenter])
              IconButton(icon: Icon(logoAt == a ? Icons.radio_button_checked : Icons.circle_outlined), onPressed: () => setState(() => logoAt = a)),
          ],
        ]),
        
]),
])),
]))),
Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
FilledButton(onPressed: share, child: Text(tl('مشاركة كصورة'))),
        OutlinedButton(onPressed: () => open(context, Forum(draft: text)), child: Text(tl('نشر النص في المنتدى'))),
      ]),
      ]));
}

// ===== ركن الأطفال =====
class Kids extends StatelessWidget {
  const Kids({super.key});
  @override
  Widget build(BuildContext context) => page(
      'المسلم الصغير',
      ListView(padding: const EdgeInsets.all(16), children: [
        link(context, 'قصص الأنبياء', Icons.auto_stories, const Prophets()),
        link(context, 'أحفظ قصار السور', Icons.school, const Hifz()),
        link(context, 'أسبّح', Icons.touch_app, const Sebha()),
        link(context, 'مسابقة', Icons.quiz, const Quiz()),
        link(context, 'لعبة ترتيب الحروف', Icons.extension, const Letters()),
        link(context, 'كيف أصلي', Icons.mosque, const PrayerGuide()),
        const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('أتعلم الصلاة:\n1. أتوضأ وأستقبل القبلة وأنوي.\n2. أكبر: الله أكبر.\n3. أقرأ الفاتحة وسورة.\n4. أركع: سبحان ربي العظيم.\n5. أرفع: سمع الله لمن حمده، ربنا ولك الحمد.\n6. أسجد مرتين: سبحان ربي الأعلى.\n7. أتشهد ثم أسلّم.', style: TextStyle(fontSize: 18, height: 2)))),
      ]));
}

class Quiz extends StatefulWidget {
  const Quiz({super.key});
  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  static const all = [
    ('كم عدد أركان الإيمان؟', ['ستة', 'خمسة', 'سبعة'], 0),
    ('ما أول ما نزل من القرآن؟', ['الفاتحة', 'اقرأ', 'المدثر'], 1),
    ('من النبي الملقب بخليل الله؟', ['آدم', 'إدريس', 'إبراهيم'], 2),
    ('ماذا نقول قبل الأكل؟', ['بسم الله', 'الحمد لله', 'الله أكبر'], 0),
    ('ماذا نقول بعد العطاس؟', ['بسم الله', 'الحمد لله', 'سبحان الله'], 1),
    ('كم ركعة في الفجر؟', ['ثلاث', 'أربع', 'ركعتان'], 2),
    ('من النبي الذي أُلين له الحديد؟', ['داود', 'نوح', 'لوط'], 0),
    ('ما أقصر سورة؟', ['الفلق', 'الكوثر', 'الناس'], 1),
    ('في أي شهر ليلة القدر؟', ['رجب', 'شوال', 'رمضان'], 2),
    ('ماذا نفعل قبل الصلاة؟', ['الوضوء', 'الأكل', 'النوم'], 0),
    ('من أول مؤذن في الإسلام؟', ['أنس', 'بلال', 'زيد'], 1),
    ('من أم المؤمنين الأولى؟', ['عائشة', 'حفصة', 'خديجة'], 2),
    ('ما عيدنا بعد رمضان؟', ['عيد الفطر', 'عيد الأضحى', 'عاشوراء'], 0),
    ('من النبي الذي كان في بطن الحوت؟', ['يوسف', 'يونس', 'يحيى'], 1),
    ('ما السورة التي تعدل ثلث القرآن؟', ['يس', 'الملك', 'الإخلاص'], 2),
    ('أين نزل الوحي أول مرة؟', ['غار حراء', 'غار ثور', 'جبل أحد'], 0),
    ('ما اسم أم النبي ﷺ؟', ['آمنة', 'خديجة', 'فاطمة'], 0),
    ('أين ولد النبي ﷺ؟', ['المدينة', 'مكة', 'الطائف'], 1),
    ('ما أطول سورة؟', ['النساء', 'آل عمران', 'البقرة'], 2),
    ('من بنى السفينة؟', ['نوح', 'هود', 'صالح'], 0),
    ('من كليم الله؟', ['عيسى', 'موسى', 'داود'], 1),
    ('ما قبلة المسلمين؟', ['المسجد النبوي', 'الأقصى', 'الكعبة'], 2),
    ('كم ركعة في المغرب؟', ['ثلاث', 'أربع', 'اثنتان'], 0),
    ('أول سورة في المصحف؟', ['البقرة', 'الفاتحة', 'الناس'], 1),
    ('من صاحب النبي في الغار؟', ['عمر', 'علي', 'أبو بكر'], 2),
    ('ما آية قوم صالح؟', ['الناقة', 'العصا', 'الطير'], 0),
    ('من علمه الله منطق الطير؟', ['يوسف', 'سليمان', 'زكريا'], 1),
    ('كم جزءًا في القرآن؟', ['20', '40', '30'], 2),
    ('من الملَك الذي نزل بالوحي؟', ['جبريل', 'ميكائيل', 'إسرافيل'], 0),
    ('ما أقصر سورة؟', ['الإخلاص', 'الكوثر', 'العصر'], 1),
    ('كم عدد أركان الإسلام؟', ['خمسة', 'ستة', 'أربعة'], 0),
    ('من أول الأنبياء؟', ['نوح', 'آدم', 'إبراهيم'], 1),
    ('كم عدد سور القرآن؟', ['100', '120', '114'], 2),
    ('من النبي الذي ابتلعه الحوت؟', ['يونس', 'يوسف', 'أيوب'], 0),
    ('كم صلاة مفروضة في اليوم؟', ['ثلاث', 'خمس', 'سبع'], 1),
    ('في أي شهر نصوم؟', ['شعبان', 'رجب', 'رمضان'], 2),
  ];
  int i = 0, score = 0;
  final more = <(String, List<String>, int)>[];
  (String, List<String>, int) make(String q, String right, String a, String b) {
    final o = [right, a, b]..shuffle();
    return (q, o, o.indexOf(right));
  }

  Future<void> fromQuran() async {
    final q = await asset('quran') as List;
    String name(int n) => '${q[n % q.length]['name']}';
    for (var n = 0; n < q.length; n++) {
      final count = (q[n]['verses'] as List).length;
      more.add(make('كم عدد آيات سورة ${name(n)}؟', '$count', '${count + 3}', '${count + 7}'));
      if (n < q.length - 1) more.add(make('ما السورة التي بعد سورة ${name(n)}؟', name(n + 1), name(n + 3), name(n + 5)));
      if (n > 0) more.add(make('ما السورة التي قبل سورة ${name(n)}؟', name(n - 1), name(n + 2), name(n + 4)));
    }
    if (mounted && i == 0) setState(() => questions = next());
  }

  late List<(String, List<String>, int)> questions = next();
  @override
  void initState() {
    super.initState();
    fromQuran();
    fetch();
  }

  // أسئلة جديدة من ملف على GitHub، تُضاف دون تحديث التطبيق
  Future<void> fetch() async {
    final c = HttpClient();
    try {
      final r = await (await c.getUrl(Uri.parse('https://raw.githubusercontent.com/hodash778-design/rafiq/main/questions.json'))).close();
      final list = jsonDecode(await r.transform(utf8.decoder).join()) as List;
      final online = [for (final x in list) ('${x[0]}', List<String>.from(x[1]), x[2] as int)];
      final seen = prefs.getStringList('seen') ?? [];
      final fresh = online.where((x) => !seen.contains(x.$1)).take(6).toList()..shuffle();
      if (mounted && i == 0 && fresh.isNotEmpty) {
        setState(() => questions = [...fresh, ...questions].take(6).toList());
        prefs.setStringList('seen', [...seen, for (final x in fresh) x.$1]);
      }
    } catch (_) {
    } finally {
      c.close();
    }
  }

  // لا يتكرر سؤال حتى تنتهي كل الأسئلة
  List<(String, List<String>, int)> next() {
    var seen = prefs.getStringList('seen') ?? [];
    var left = [...all, ...more].where((x) => !seen.contains(x.$1)).toList();
    if (left.length < 6) {
      seen = [];
      left = [...all, ...more];
    }
    left.shuffle();
    final take = left.take(6).toList();
    prefs.setStringList('seen', [...seen, for (final x in take) x.$1]);
    return take;
  }

  @override
  Widget build(BuildContext context) => page(
      'مسابقة',
      Center(
          child: i == questions.length
              ? Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('أحسنت! $score من ${questions.length}', style: const TextStyle(fontSize: 24)),
                  FilledButton(onPressed: () => setState(() {
                        i = score = 0;
                        questions = next();
                      }), child: Text(tl('مرة أخرى'))),
                ])
              : Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(questions[i].$1, style: const TextStyle(fontSize: 22)),
                  for (var k = 0; k < 3; k++)
                    Padding(
                        padding: const EdgeInsets.all(6),
                        child: OutlinedButton(
                            onPressed: () => setState(() {
                                  if (k == questions[i].$3) score++;
                                  i++;
                                }),
                            child: Text(questions[i].$2[k]))),
                ])));
}

// ===== المنتدى: نشر فوري بفلتر تلقائي، وتفاعل وتعليقات وإبلاغ =====
const posts = 'https://firestore.googleapis.com/v1/projects/rafiq-ff8e4/databases/(default)/documents';
const banned = ['http', 'www.', 'غبي', 'حمار', 'زبالة', 'يا كلب'];
const faces = {'like': '👍', 'love': '❤️', 'angry': '😠'};

Future<dynamic> post(String url, Object? body, {String? token, bool form = false, String method = 'POST'}) async {
  final c = HttpClient();
  try {
    final r = await c.openUrl(method, Uri.parse(url));
    if (token != null) r.headers.add('Authorization', 'Bearer $token');
    if (body != null) {
      r.headers.contentType = form ? ContentType('application', 'x-www-form-urlencoded') : ContentType.json;
      r.add(utf8.encode(form ? body as String : jsonEncode(body)));
    }
    final res = await r.close();
    final data = jsonDecode(await res.transform(utf8.decoder).join());
    if (res.statusCode != 200) throw Exception('${res.statusCode} ${data is Map ? data['error'] : data}');
    return data;
  } finally {
    c.close();
  }
}

/// يكتب باسم المستخدم المسجل، ويعرض سبب الفشل إن وجد
Future<bool> write(BuildContext context, Future<void> Function(String token, String uid) run) async {
  final refresh = prefs.getString('refresh');
  if (refresh == null) {
    open(context, const Login());
    return false;
  }
  try {
    final t = await post('https://securetoken.googleapis.com/v1/token?key=$firebaseKey', 'grant_type=refresh_token&refresh_token=$refresh', form: true);
    await prefs.setString('uid', '${t['user_id']}');
    await run(t['id_token'], t['user_id']);
    return true;
  } catch (e) {
    final m = '$e'.contains('403') ? 'لم يُقبل النص، أو قواعد Firestore الجديدة لم تُنشر بعد' : 'تعذر الإرسال: $e';
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    return false;
  }
}

Future<String?> cleanText(BuildContext context, String title, [String? ready]) async {
  final text = ready ?? await ask(context, title);
  if (text == null) return null;
  if (text.length >= 1000 || banned.any(text.toLowerCase().contains)) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tl('النص طويل جدًا أو فيه رابط أو لفظ غير لائق'))));
    return null;
  }
  return text;
}

Map textFields(String text) => {'fields': {'text': {'stringValue': text}}};
Future<List> docs(String path) async => (await post('$posts/$path', null, method: 'GET'))['documents'] as List? ?? [];

/// الاسم الثنائي، يُطلب مرة واحدة
Future<String?> forumName(BuildContext context) async {
  final saved = prefs.getString('forumName');
  if (saved != null) return saved;
  final v = await cleanText(context, 'اكتب اسمك الثنائي');
  if (v == null) return null;
  final name = v.trim();
  if (name.split(RegExp(r'\s+')).length < 2 || name.length >= 40) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tl('اكتب الاسم الأول واسم العائلة'))));
    return null;
  }
  await prefs.setString('forumName', name);
  return name;
}

String field(Map d, String k) => '${(d['fields']?[k] as Map?)?.values.first ?? ''}';

bool alive(Map d) {
  final days = int.tryParse(field(d, 'days'));
  final made = DateTime.tryParse('${d['createTime']}');
  return days == null || made == null || DateTime.now().isBefore(made.add(Duration(days: days)));
}

class Forum extends StatefulWidget {
  final String? draft;
  const Forum({super.key, this.draft});
  @override
  State<Forum> createState() => _ForumState();
}

class _ForumState extends State<Forum> {
  late Future<List<(String, String, Map)>> data = load();
  @override
  void initState() {
    super.initState();
    if (widget.draft != null) WidgetsBinding.instance.addPostFrameCallback((_) => add(widget.draft));
  }

  Future<List<(String, String, Map)>> load() async {
    final rows = await post('$posts:runQuery', {
      'structuredQuery': {
        'from': [{'collectionId': 'posts'}],
        'where': {'fieldFilter': {'field': {'fieldPath': 'approved'}, 'op': 'EQUAL', 'value': {'booleanValue': true}}},
        'limit': 100
      }
    }) as List;
    final found = [for (final r in rows) if (r['document'] != null) r['document']];
    found.sort((a, b) => '${b['createTime']}'.compareTo('${a['createTime']}'));
    return [for (final d in found) if (alive(d as Map)) ('${d['name']}'.split('/').last, field(d, 'text'), d)];
  }

  void reload() {
    if (mounted) setState(() { data = load(); });
  }

  Future<void> add([String? ready]) async {
    final text = await cleanText(context, 'اكتب مشاركتك', ready);
    if (text == null || !mounted) return;
    final name = await forumName(context);
    if (name == null || !mounted) return;
    final days = await showDialog<int>(
        context: context,
        builder: (d) => SimpleDialog(title: Text(tl('يختفي المنشور بعد')), children: [
              for (final (n, label) in const [(1, 'يوم'), (2, 'يومين'), (3, '3 أيام')]) SimpleDialogOption(onPressed: () => Navigator.pop(d, n), child: Text(label)),
            ]));
    if (days == null || !mounted) return;
    final ok = await write(context, (token, uid) async {
      await post('$posts/posts', {'fields': {'text': {'stringValue': text}, 'approved': {'booleanValue': true}, 'name': {'stringValue': name}, 'uid': {'stringValue': uid}, 'avatar': {'integerValue': '${prefs.getInt('avatar') ?? 0}'}, 'days': {'integerValue': '$days'}}}, token: token);
    });
    if (ok) reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(tl('المنتدى')), actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: reload)]),
      floatingActionButton: FloatingActionButton(onPressed: add, child: const Icon(Icons.edit)),
      body: FutureBuilder(
          future: data,
          builder: (_, s) {
            if (s.hasError) return Center(child: Text(tl('المنتدى غير مفعّل بعد أو لا يوجد إنترنت')));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            if (s.data!.isEmpty) return Center(child: Text(tl('لا توجد مشاركات بعد')));
            return ListView(children: [for (final (id, text, d) in s.data!) PostCard(id, text, d, reload, key: ValueKey(id))]);
          }));
}

class PostCard extends StatefulWidget {
  final String id, text;
  final Map doc;
  final VoidCallback onDelete;
  const PostCard(this.id, this.text, this.doc, this.onDelete, {super.key});
  @override
  State<PostCard> createState() => _PostState();
}

class _PostState extends State<PostCard> {
  final counts = <String, int>{};
  List<String> comments = [];
  List<String> who = [];
  int reports = 0;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await docs('posts/${widget.id}/reactions');
      final c = await docs('posts/${widget.id}/comments');
      final x = await docs('posts/${widget.id}/reports');
      if (!mounted) return;
      setState(() {
        counts.clear();
        for (final d in r) {
          final k = '${d['fields']['type']['stringValue']}';
          counts[k] = (counts[k] ?? 0) + 1;
        }
        comments = [for (final d in c) field(d, 'name').isEmpty ? field(d, 'text') : '${field(d, 'name')}: ${field(d, 'text')}'];
        who = [for (final d in r) '${faces[field(d, 'type')] ?? ''} ${field(d, 'name').isEmpty ? 'مستخدم' : field(d, 'name')}'];
        reports = x.length;
      });
    } catch (_) {}
  }

  Future<void> send(String path, String Function(String uid) doc, Map fields) async {
    final ok = await write(context, (token, uid) async {
      final d = doc(uid);
      await post('$posts/posts/${widget.id}/$path${d.isEmpty ? '' : '/$d'}', fields, token: token, method: d.isEmpty ? 'POST' : 'PATCH');
    });
    if (ok && path == 'reports' && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tl('تم الإبلاغ'))));
    if (ok) await load();
  }

  @override
  Widget build(BuildContext context) {
    if (reports >= 3) return const SizedBox();
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (field(widget.doc, 'name').isNotEmpty)
                Row(children: [
                  avatar(int.tryParse(field(widget.doc, 'avatar'))?.clamp(0, 39) ?? 0),
                  const SizedBox(width: 8),
                  Expanded(child: Text(field(widget.doc, 'name'), style: const TextStyle(fontWeight: FontWeight.bold))),
                  if (field(widget.doc, 'uid') == prefs.getString('uid'))
                    IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok = await write(context, (token, uid) async {
                            await post('$posts/posts/${widget.id}', null, token: token, method: 'DELETE');
                          });
                          if (ok) widget.onDelete();
                        }),
                ]),
              Text(widget.text, style: const TextStyle(fontSize: 18, height: 1.8)),
              Row(children: [
                for (final f in faces.entries)
                  TextButton(onPressed: () async {
                    final name = await forumName(context);
                    if (name != null) await send('reactions', (uid) => uid, {'fields': {'type': {'stringValue': f.key}, 'name': {'stringValue': name}}});
                  }, child: Text('${f.value} ${counts[f.key] ?? 0}')),
                const Spacer(),
                IconButton(
                    icon: const Icon(Icons.flag_outlined),
                    tooltip: tl('إبلاغ'),
                    onPressed: () => send('reports', (uid) => uid, {'fields': {}})),
              ]),
              if (who.isNotEmpty)
                TextButton(
                    onPressed: () => showDialog(context: context, builder: (_) => SimpleDialog(title: Text(tl('من تفاعل')), children: [for (final w in who) SimpleDialogOption(child: Text(w))])),
                    child: Text(tl('من تفاعل؟'))),
              for (final c in comments) Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text('💬 $c')),
              TextButton.icon(
                  icon: const Icon(Icons.comment),
                  label: Text(tl('أضف تعليقًا')),
                  onPressed: () async {
                    final text = await cleanText(context, 'تعليقك');
                    if (text == null || !context.mounted) return;
                    final name = await forumName(context);
                    if (name != null) await send('comments', (_) => '', {'fields': {'text': {'stringValue': text}, 'name': {'stringValue': name}}});
                  }),
            ])));
  }
}
