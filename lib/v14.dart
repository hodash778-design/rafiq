import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'lang.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'adhan_alerts.dart';
import 'extra.dart';
import 'main.dart';
import 'more.dart';
import 'pro.dart';

const appLink = 'https://github.com/hodash778-design/rafiq/releases/latest/download/app-release.apk';

// ===== تلاوة آية واحدة بثلاثة قراء =====
const ayahReaders = {'العفاسي': 'Alafasy_128kbps', 'الحصري': 'Husary_128kbps', 'المنشاوي': 'Minshawy_Murattal_128kbps'};
Future<void> playUrl(String url, String title) async {
  try {
    await quranPlayer.stop();
    await quranPlayer.setAudioSource(AudioSource.uri(Uri.parse(url), tag: MediaItem(id: url, title: title)));
    quranPlayer.play();
  } catch (e) {
    debugPrint('$title: $e');
  }
}

void ayahSheet(BuildContext c, int s, int v) => showModalBottomSheet(
    context: c,
    builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final r in ayahReaders.entries)
            ListTile(
                leading: const Icon(Icons.play_circle),
                title: Text('استمع للآية $v بصوت ${r.key}'),
                onTap: () => playUrl('https://everyayah.com/data/${r.value}/${'$s'.padLeft(3, '0')}${'$v'.padLeft(3, '0')}.mp3', 'آية $v')),
        ])));

// ===== الإذاعة =====
class Radios extends StatefulWidget {
  const Radios({super.key});
  @override
  State<Radios> createState() => _RadiosState();
}

class _RadiosState extends State<Radios> {
  static const cairo = ('إذاعة القرآن الكريم من القاهرة', 'https://stream.radiojar.com/8s5u5tpdtwzuv');
  late final data = load();
  String q = '';
  Future<List<(String, String)>> load() async {
    final c = HttpClient();
    try {
      final r = await (await c.getUrl(Uri.parse('https://mp3quran.net/api/v3/radios?language=ar'))).close();
      final l = jsonDecode(await r.transform(utf8.decoder).join())['radios'] as List;
      return [cairo, for (final x in l) ('${x['name']}', '${x['url']}')];
    } catch (_) {
      return [cairo];
    } finally {
      c.close();
    }
  }

  @override
  Widget build(BuildContext context) => page(
      'الإذاعات',
      FutureBuilder(
          future: data,
          builder: (_, s) {
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final l = s.data!.where((e) => e.$1.contains(q)).toList();
            return Column(children: [
              TextField(decoration: InputDecoration(labelText: tl('ابحث عن إذاعة')), onChanged: (v) => setState(() => q = v)),
              StreamBuilder(
                  stream: quranPlayer.playingStream,
                  builder: (_, p) => IconButton(iconSize: 56, icon: Icon(p.data == true ? Icons.pause_circle : Icons.radio), onPressed: () => quranPlayer.playing ? quranPlayer.pause() : quranPlayer.play())),
              Expanded(child: ListView.builder(itemCount: l.length, itemBuilder: (_, i) => Card(child: ListTile(leading: const Icon(Icons.sensors), title: Text(l[i].$1), onTap: () => playUrl(l[i].$2, l[i].$1))))),
            ]);
          }));
}

// ===== السبحة: ميدالية مزخرفة وعداد إلكتروني =====
class Medal extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero), r = s.width / 2;
    canvas.drawCircle(c, r, Paint()..shader = const RadialGradient(colors: [Color(0xFF1D7A5C), Color(0xFF042018)]).createShader(Offset.zero & s));
    final g = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = const Color(0xFFE8C872);
    for (final k in [0.98, 0.9, 0.5]) {
      canvas.drawCircle(c, r * k, g);
    }
    for (var i = 0; i < 16; i++) {
      final a = i * pi / 8;
      canvas.drawCircle(c + Offset(cos(a), sin(a)) * r * .7, r * .2, g);
    }
  }

  @override
  bool shouldRepaint(Medal old) => false;
}

Widget sebhaFace(int style, int n) => style == 2
    ? SizedBox(width: 260, height: 260, child: CustomPaint(painter: Medal(), child: Center(child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.bold)))))
    : Container(
        width: 220,
        height: 270,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(110), bottom: Radius.circular(80)),
            gradient: const LinearGradient(begin: Alignment.topLeft, colors: [Color(0xFF2A2F33), Color(0xFF0B0D0E)]),
            border: Border.all(color: const Color(0xFFE8C872), width: 4)),
        child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Container(width: 150, padding: const EdgeInsets.all(8), color: const Color(0xFFB7D3B0), child: Text('$n'.padLeft(5, '0'), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.black, fontSize: 34, fontFamily: 'monospace'))),
          Container(width: 90, height: 90, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xFFFFE7A3), Color(0xFF9C7A2B)]))),
        ]));

// ===== إشعارات تذكيرية بفاصل عشوائي بين 50 و240 دقيقة =====
const reminders = [
  'قال ﷺ: «أفضل الصلاة بعد الفريضة صلاة الليل» رواه مسلم',
  'قال ﷺ: «من قال سبحان الله وبحمده في يوم مائة مرة حطت خطاياه وإن كانت مثل زبد البحر» متفق عليه',
  'قال ﷺ: «والله إني لأستغفر الله وأتوب إليه في اليوم أكثر من سبعين مرة» رواه البخاري',
  'قال ﷺ: «الصدقة تطفئ الخطيئة كما يطفئ الماء النار» رواه الترمذي',
  'قال ﷺ: «من صلى علي صلاة صلى الله عليه بها عشرًا» رواه مسلم',
  'قال ﷺ: «كلمتان خفيفتان على اللسان ثقيلتان في الميزان، حبيبتان إلى الرحمن: سبحان الله وبحمده، سبحان الله العظيم» متفق عليه',
  'قال ﷺ: «تبسمك في وجه أخيك لك صدقة» رواه الترمذي',
];
const _verses = [(1,5),(2,45),(2,152),(2,153),(2,155),(2,186),(2,195),(2,197),(2,201),(2,216),(2,222),(2,261),(2,286),(3,8),(3,31),(3,103),(3,133),(3,134),(3,139),(3,159),(3,173),(3,185),(3,200),(4,36),(4,103),(4,110),(5,2),(6,162),(7,23),(7,56),(7,156),(7,199),(7,204),(8,2),(8,33),(8,46),(9,51),(9,119),(10,57),(10,62),(11,88),(11,114),(11,115),(12,87),(13,11),(13,28),(14,7),(14,40),(15,49),(16,90),(16,97),(16,128),(17,23),(17,24),(17,80),(18,10),(18,46),(20,14),(20,25),(20,114),(20,132),(21,35),(21,87),(23,1),(23,118),(24,22),(24,31),(25,63),(25,74),(27,19),(28,24),(29,45),(29,69),(31,17),(33,41),(33,56),(33,70),(35,5),(39,10),(39,53),(40,60),(41,30),(41,34),(42,19),(46,15),(47,7),(49,10),(49,12),(50,16),(51,56),(55,60),(57,4),(59,18),(63,9),(64,11),(65,2),(65,3),(66,8),(73,8),(87,14),(93,5),(94,5),(94,6),(99,7),(103,3)];

const _hadith = [
  '«من قال: لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، في يوم مائة مرة، كانت له عدل عشر رقاب» متفق عليه',
  '«من قرأ حرفًا من كتاب الله فله به حسنة، والحسنة بعشر أمثالها» رواه الترمذي',
  '«من صلى البردين دخل الجنة» متفق عليه',
  '«ركعتا الفجر خير من الدنيا وما فيها» رواه مسلم',
  '«من قال: سبحان الله العظيم وبحمده، غرست له نخلة في الجنة» رواه الترمذي',
  '«لا حول ولا قوة إلا بالله كنز من كنوز الجنة» متفق عليه',
  '«من بنى مسجدًا لله بنى الله له في الجنة مثله» متفق عليه',
  '«أحب الكلام إلى الله أربع: سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر» رواه مسلم',
  '«الطهور شطر الإيمان، والحمد لله تملأ الميزان» رواه مسلم',
  '«من صلى العشاء في جماعة فكأنما قام نصف الليل، ومن صلى الصبح في جماعة فكأنما صلى الليل كله» رواه مسلم',
  '«من صام رمضان ثم أتبعه ستًّا من شوال كان كصيام الدهر» رواه مسلم',
  '«صيام يوم عرفة أحتسب على الله أن يكفر السنة التي قبله والسنة التي بعده» رواه مسلم',
  '«من سلك طريقًا يلتمس فيه علمًا سهل الله له به طريقًا إلى الجنة» رواه مسلم',
  '«من دل على خير فله مثل أجر فاعله» رواه مسلم',
  '«ما نقصت صدقة من مال» رواه مسلم',
  '«اتقوا النار ولو بشق تمرة» متفق عليه',
  '«من توضأ فأحسن الوضوء خرجت خطاياه من جسده» رواه مسلم',
  '«أقرب ما يكون العبد من ربه وهو ساجد، فأكثروا الدعاء» رواه مسلم',
  '«من نفّس عن مؤمن كربة من كرب الدنيا نفّس الله عنه كربة من كرب يوم القيامة» رواه مسلم',
  '«الكلمة الطيبة صدقة» متفق عليه',
  '«من صلى اثنتي عشرة ركعة في يوم وليلة بني له بهن بيت في الجنة» رواه مسلم',
  '«خيركم من تعلم القرآن وعلمه» رواه البخاري',
  '«اقرؤوا القرآن فإنه يأتي يوم القيامة شفيعًا لأصحابه» رواه مسلم',
  '«من قام ليلة القدر إيمانًا واحتسابًا غفر له ما تقدم من ذنبه» متفق عليه',
  '«من فطّر صائمًا كان له مثل أجره» رواه الترمذي',
  '«الراحمون يرحمهم الرحمن» رواه أبو داود والترمذي',
];

Future<List<String>> _tips() async {
  final q = jsonDecode(await rootBundle.loadString('assets/quran.json')) as List;
  // حديث ثم آية بالتناوب، والأحاديث ذات الأجر أولًا، بلا تكرار
  final first = <String>{..._hadith, ...reminders}.toList();
  final verses = [for (final (s, a) in _verses) '﴿${q[s - 1]['verses'][a - 1]['text']}﴾ [${q[s - 1]['name']}: $a]']..shuffle(Random(7));
  return [
    for (var i = 0; i < first.length || i < verses.length; i++) ...[
      if (i < first.length) first[i],
      if (i < verses.length) verses[i],
    ],
  ];
}

Future<void> scheduleTips(bool on) async {
  await initNotes();
  await clear(500, 40);
  await clear(5000, 140);
  if (on && await allowed()) {
    // ترتيب عشوائي ثابت ومؤشر محفوظ: لا تتكرر رسالة حتى تنتهي القائمة كلها
    final all = await _tips();
    // مواعيد عشوائية (55-120 دقيقة) من 7 صباحًا إلى 11 مساءً، تتكرر كل أسبوع دون فتح التطبيق
    // البذرة محفوظة حتى لا تتغير المواعيد عند فتح التطبيق
    final seed = prefs.getInt('tipSeed') ?? Random().nextInt(1 << 30);
    await prefs.setInt('tipSeed', seed);
    final r = Random(seed), now = DateTime.now();
    var n = 0;
    for (var day = 1; day <= 7; day++) {
      for (var m = 420 + r.nextInt(60); m < 1380; m += 55 + r.nextInt(66)) {
        var d = (day - now.weekday) % 7;
        if (!DateTime(now.year, now.month, now.day + d, 0, m).isAfter(now)) d += 7;
        final odd = n.isOdd;
        await at(5000 + n, DateTime(now.year, now.month, now.day + d, 0, m), 'رفيق مسلم', all[n % all.length], odd ? 'bird_calm_a' : 'bird_calm_b', odd ? 'bird' : 'bird2', DateTimeComponents.dayOfWeekAndTime);
        n++;
      }
    }
  } else {
    await prefs.remove('tipSeed');
  }
  await prefs.setBool('tips', on);
}

// ===== قصص =====
const stories = {
  'آدم': 'أخبر الله ملائكته أنه جاعل في الأرض خليفة. خلق آدم عليه السلام من طين، ونفخ فيه من روحه، وعلّمه أسماء الأشياء كلها، ثم سأل الملائكة عنها فقالوا: سبحانك لا علم لنا إلا ما علمتنا. فأنبأهم آدم بها.\n\nوأمر الله الملائكة بالسجود لآدم سجود تكريم، فسجدوا إلا إبليس أبى واستكبر وقال: أنا خير منه. فطرده الله من رحمته.\n\nوأسكن الله آدم وزوجه حواء الجنة، يأكلان منها حيث شاءا، ونهاهما عن شجرة واحدة. فوسوس لهما الشيطان وأقسم أنه ناصح، فأكلا منها. ندما فورًا وقالا: ربنا ظلمنا أنفسنا وإن لم تغفر لنا وترحمنا لنكونن من الخاسرين. فتاب الله عليهما، وأهبطهما إلى الأرض ليبدأ الإنسان رحلته.\n\nالعبرة: الخطأ يُصلحه الاعتذار والتوبة، والكِبر يُهلك صاحبه.\n(البقرة 30-39، الأعراف 11-25)',
  'نوح': 'عاش قوم نوح يعبدون أصنامًا سموها ودًّا وسواعًا ويغوث ويعوق ونسرًا. فأرسل الله إليهم نوحًا عليه السلام يدعوهم إلى عبادة الله وحده.\n\nدعاهم ليلًا ونهارًا، سرًّا وجهرًا، ألف سنة إلا خمسين عامًا، وكانوا يضعون أصابعهم في آذانهم، ولم يؤمن معه إلا قليل.\n\nفأمره الله أن يصنع سفينة، فصار يصنعها على اليابسة وقومه يسخرون منه. فلما جاء الأمر انفتحت السماء بالمطر وتفجرت الأرض عيونًا، فركب المؤمنون ومعهم من كل زوجين اثنين، وقال: بسم الله مجراها ومرساها.\n\nونادى نوح ابنه ليركب، فأبى وقال: سآوي إلى جبل يعصمني من الماء. فحال بينهما الموج. ثم أمر الله السماء أن تقلع والأرض أن تبلع ماءها، واستوت السفينة على الجودي.\n\nالعبرة: الصبر في الدعوة، وأن النجاة بالإيمان لا بالنسب.\n(هود 25-48، نوح)',
  'إبراهيم': 'نشأ إبراهيم عليه السلام بين قوم يعبدون الأصنام، وكان أبوه منهم. فكان يسأل أباه برفق: يا أبت لم تعبد ما لا يسمع ولا يبصر؟\n\nوفي يوم خرج القوم إلى عيدهم، فكسر الأصنام إلا كبيرها. فلما رجعوا وسألوه قال: بل فعله كبيرهم هذا فاسألوهم إن كانوا ينطقون! فعرفوا أنها لا تنطق، لكنهم عاندوا وأشعلوا نارًا عظيمة وألقوه فيها. فقال الله: يا نار كوني بردًا وسلامًا على إبراهيم. فخرج سالمًا.\n\nثم هاجر، وترك هاجر وابنه إسماعيل بوادٍ لا زرع فيه بأمر الله. سعت هاجر بين الصفا والمروة تبحث عن الماء، فنبع زمزم.\n\nولما كبر إسماعيل رأى إبراهيم في المنام أنه يذبحه، فقال الابن: يا أبت افعل ما تؤمر. فلما استسلما فداه الله بذبح عظيم. ثم رفعا معًا قواعد الكعبة.\n\nالعبرة: الثقة بالله وطاعته.\n(الأنبياء 51-70، الصافات 99-111، البقرة 127)',
  'يونس': 'أرسل الله يونس عليه السلام إلى أهل نينوى، فدعاهم فلم يستجيبوا، فخرج غاضبًا قبل أن يأذن الله له.\n\nركب سفينة، فاضطرب بها البحر، فاقترعوا على من يُلقى، فخرجت القرعة عليه. فالتقمه الحوت.\n\nفي ظلمة الليل والبحر وبطن الحوت نادى: لا إله إلا أنت سبحانك إني كنت من الظالمين. فاستجاب الله له ونجاه من الغم، وألقاه الحوت على الشاطئ ضعيفًا، فأنبت الله عليه شجرة من يقطين تظله.\n\nثم رجع إلى قومه، وكانوا قد آمنوا، وهم مائة ألف أو يزيدون.\n\nالعبرة: لا تيأس، فالتسبيح والدعاء يفرجان الكرب.\n(الأنبياء 87-88، الصافات 139-148)',
};

// ===== ترتيب الحروف =====
class Letters extends StatefulWidget {
  const Letters({super.key});
  @override
  State<Letters> createState() => _LettersState();
}

class _LettersState extends State<Letters> {
  final words = ['آدم', 'نوح', 'هود', 'صالح', 'إبراهيم', 'يوسف', 'موسى', 'عيسى', 'محمد', 'يونس', 'أيوب', 'داود', 'سليمان', 'مكة', 'رمضان', 'صلاة', 'زكاة', 'قرآن', 'إسحاق', 'يعقوب', 'إسماعيل', 'لوط', 'شعيب', 'هارون', 'زكريا', 'يحيى', 'إلياس', 'إدريس', 'مريم', 'خديجة', 'عائشة', 'فاطمة', 'بلال', 'عمر', 'عثمان', 'علي', 'حمزة', 'المدينة', 'القدس', 'الكعبة', 'زمزم', 'عرفة', 'منى', 'صيام', 'سحور', 'إفطار', 'تراويح', 'قيام', 'صدقة', 'حج', 'عمرة', 'وضوء', 'أذان', 'إقامة', 'مسجد', 'محراب', 'منبر', 'إمام', 'سجود', 'ركوع', 'تسبيح', 'دعاء', 'استغفار', 'توبة', 'صبر', 'شكر', 'أمانة', 'صدق', 'إحسان', 'رحمة', 'بركة', 'جنة', 'هلال', 'فانوس', 'تمر', 'عيد', 'الفاتحة', 'البقرة', 'الكهف', 'الرحمن', 'الملك', 'الإخلاص', 'الفلق', 'الناس']..shuffle();
  int i = 0;
  late List<String> mixed = mix();
  String typed = '';
  final used = <int>{};
  List<String> mix() => words[i].split('')..shuffle();
  @override
  Widget build(BuildContext context) => page(
      'رتب الحروف (${i + 1}/${words.length})',
      SizedBox(width: double.infinity, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(typed.isEmpty ? '؟' : typed, style: const TextStyle(fontSize: 40)),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          for (var k = 0; k < mixed.length; k++)
            FilledButton(
                onPressed: used.contains(k)
                    ? null
                    : () => setState(() {
                          typed += mixed[k];
                          used.add(k);
                        }),
                child: Text(mixed[k], style: const TextStyle(fontSize: 26)))
        ]),
        const SizedBox(height: 20),
        if (typed == words[i])
          FilledButton(
              onPressed: () => setState(() {
                    i = (i + 1) % words.length;
                    typed = '';
                    used.clear();
                    mixed = mix();
                  }),
              child: Text(tl('أحسنت! التالي')))
        else
          TextButton(onPressed: () => setState(() { typed = ''; used.clear(); }), child: Text(tl('امسح'))),
      ])));
}

class PrayerGuide extends StatelessWidget {
  const PrayerGuide({super.key});
  static const steps = [
    ('التكبير', 'الله أكبر'),
    ('الاستفتاح', 'سبحانك اللهم وبحمدك، وتبارك اسمك، وتعالى جدك، ولا إله غيرك'),
    ('القراءة', 'أعوذ بالله من الشيطان الرجيم، ثم الفاتحة، ثم ما تيسر من القرآن'),
    ('الركوع', 'سبحان ربي العظيم (ثلاثًا)'),
    ('الرفع', 'سمع الله لمن حمده، ربنا ولك الحمد'),
    ('السجود', 'سبحان ربي الأعلى (ثلاثًا)'),
    ('بين السجدتين', 'رب اغفر لي'),
    ('التشهد', 'التحيات لله والصلوات والطيبات، السلام عليك أيها النبي ورحمة الله وبركاته، السلام علينا وعلى عباد الله الصالحين، أشهد أن لا إله إلا الله، وأشهد أن محمدًا عبده ورسوله'),
    ('الصلاة الإبراهيمية', 'اللهم صل على محمد وعلى آل محمد كما صليت على إبراهيم وعلى آل إبراهيم إنك حميد مجيد، اللهم بارك على محمد وعلى آل محمد كما باركت على إبراهيم وعلى آل إبراهيم إنك حميد مجيد'),
    ('التسليم', 'السلام عليكم ورحمة الله، يمينًا ثم يسارًا'),
  ];
  @override
  Widget build(BuildContext context) => page('كيف أصلي', ListView(children: [for (final (a, b) in steps) Card(child: ListTile(title: Text(a), subtitle: Text(b, style: const TextStyle(fontSize: 19, height: 1.9))))]));
}
