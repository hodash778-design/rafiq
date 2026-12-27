import 'dart:convert';
import 'dart:io';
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
                    child: const Text('حفظتها، ذكّرني بالمراجعة'));
              }
              final text = '${verses[i]['text']}';
              return Card(
                  child: InkWell(
                      onTap: () => setState(() => shown.contains(i) ? shown.remove(i) : shown.add(i)),
                      child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [Text(shown.contains(i) ? '$text ﴿${i + 1}﴾' : '${text.split(' ').first} ……… ﴿${i + 1}﴾', textAlign: TextAlign.center, style: quranStyle), TextButton.icon(icon: const Icon(Icons.mic), label: const Text('اسمع وسجّل وقارن'), onPressed: () => open(context, Practice(widget.number, i + 1, text)))]))));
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
          appBar: AppBar(title: const Text('السيرة والتاريخ'), bottom: const TabBar(tabs: [Tab(text: 'السيرة'), Tab(text: 'التاريخ'), Tab(text: 'الصحابة')])),
          body: TabBarView(children: [
            for (final list in [seerah, history, companions])
              ListView(children: [for (final (a, b) in list) Card(child: ListTile(title: Text(a), subtitle: Text(b, style: const TextStyle(height: 1.8))))])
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
  String text = 'رَبِّ زِدْنِي عِلْمًا\n[طه: 114]';
  Color bg = colors.first;
  double size = 28;

  Future<void> share() async {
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
      ListView(padding: const EdgeInsets.all(16), children: [
        RepaintBoundary(
            key: card,
            child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(color: bg, border: Border.all(color: const Color(0xFFD4AF5A), width: 6), borderRadius: BorderRadius.circular(24)),
                child: Column(children: [
                  const Text('☪', style: TextStyle(color: Color(0xFFD4AF5A), fontSize: 34)),
                  Text(text, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'AmiriQuran', color: Colors.white, fontSize: size, height: 2)),
                  const Text('رفيق مسلم', style: TextStyle(color: Color(0xFFD4AF5A))),
                ]))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (final c in colors) IconButton(icon: Icon(Icons.circle, color: c, size: 34), onPressed: () => setState(() => bg = c))]),
        Slider(min: 18, max: 44, value: size, onChanged: (v) => setState(() => size = v)),
        OutlinedButton(
            onPressed: () async {
              final v = await ask(context, 'اكتب النص ومصدره');
              if (v != null) setState(() => text = v);
            },
            child: const Text('اكتب نصك')),
        FilledButton(onPressed: share, child: const Text('مشاركة كصورة')),
        OutlinedButton(onPressed: () => open(context, Forum(draft: text)), child: const Text('نشر النص في المنتدى')),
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
  late List<(String, List<String>, int)> questions = next();
  @override
  void initState() {
    super.initState();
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
    var left = all.where((x) => !seen.contains(x.$1)).toList();
    if (left.length < 6) {
      seen = [];
      left = [...all];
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
                      }), child: const Text('مرة أخرى')),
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

// ===== المنتدى: Firestore، والمنشور لا يظهر إلا بعد موافقة المشرف =====
const posts = 'https://firestore.googleapis.com/v1/projects/rafiq-ff8e4/databases/(default)/documents';

Future<dynamic> post(String url, Object body, {String? token, bool form = false}) async {
  final c = HttpClient();
  try {
    final r = await c.postUrl(Uri.parse(url));
    r.headers.contentType = form ? ContentType('application', 'x-www-form-urlencoded') : ContentType.json;
    if (token != null) r.headers.add('Authorization', 'Bearer $token');
    r.add(utf8.encode(form ? body as String : jsonEncode(body)));
    final res = await r.close();
    final data = jsonDecode(await res.transform(utf8.decoder).join());
    if (res.statusCode != 200) throw Exception('${res.statusCode} ${data is Map ? data['error'] : data}');
    return data;
  } finally {
    c.close();
  }
}

class Forum extends StatefulWidget {
  final String? draft;
  const Forum({super.key, this.draft});
  @override
  State<Forum> createState() => _ForumState();
}

class _ForumState extends State<Forum> {
  late Future<List<String>> data = load();
  @override
  void initState() {
    super.initState();
    if (widget.draft != null) WidgetsBinding.instance.addPostFrameCallback((_) => add(widget.draft));
  }

  Future<List<String>> load() async {
    final rows = await post('$posts:runQuery', {
      'structuredQuery': {
        'from': [{'collectionId': 'posts'}],
        'where': {'fieldFilter': {'field': {'fieldPath': 'approved'}, 'op': 'EQUAL', 'value': {'booleanValue': true}}},
        'limit': 100
      }
    }) as List;
    return [for (final r in rows) if (r['document'] != null) '${r['document']['fields']['text']['stringValue']}'];
  }

  Future<void> add([String? ready]) async {
    final refresh = prefs.getString('refresh');
    if (refresh == null) {
      open(context, const Login());
      return;
    }
    final text = ready ?? await ask(context, 'اكتب مشاركتك');
    if (text == null) return;
    var message = 'أُرسلت، وستظهر بعد مراجعة المشرف';
    try {
      final t = await post('https://securetoken.googleapis.com/v1/token?key=$firebaseKey', 'grant_type=refresh_token&refresh_token=$refresh', form: true);
      await post('$posts/posts', {'fields': {'text': {'stringValue': text}, 'approved': {'booleanValue': false}}}, token: t['id_token']);
    } catch (e) {
      message = '$e'.contains('404') ? 'قاعدة البيانات Firestore غير مفعلة بعد' : '$e'.contains('403') ? 'قواعد Firestore تمنع النشر، ضع القواعد المطلوبة' : 'تعذر الإرسال، سجّل الدخول من جديد: $e';
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('المنتدى')),
      floatingActionButton: FloatingActionButton(onPressed: add, child: const Icon(Icons.edit)),
      body: FutureBuilder(
          future: data,
          builder: (_, s) {
            if (s.hasError) return const Center(child: Text('المنتدى غير مفعّل بعد أو لا يوجد إنترنت'));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            if (s.data!.isEmpty) return const Center(child: Text('لا توجد مشاركات بعد'));
            return ListView(children: [for (final x in s.data!) Card(child: Padding(padding: const EdgeInsets.all(14), child: Text(x)))]);
          }));
}
