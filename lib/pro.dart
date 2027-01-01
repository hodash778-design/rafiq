import 'lang.dart';
import 'archive.dart';
import 'dart:convert';
import 'dart:io';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:path_provider/path_provider.dart';
import 'azkar.dart';
import 'design.dart';
import 'library.dart';
import 'main.dart';
import 'plus.dart';
import 'more2.dart';
import 'v14.dart';
import 'more.dart';

Future<String?> ask(BuildContext context, String title) {
  var v = '';
  return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(title: Text(title), content: TextField(autofocus: true, onChanged: (x) => v = x), actions: [
            TextButton(onPressed: () => Navigator.pop(c, v.trim().isEmpty ? null : v.trim()), child: Text(tl('حفظ')))
          ]));
}

class Reciters extends StatefulWidget {
  const Reciters({super.key});
  @override
  State<Reciters> createState() => _RecitersState();
}

class _RecitersState extends State<Reciters> {
  String q = '';
  late final data = load();
  Future<List> load() async {
    final c = HttpClient();
    try {
      final r = await (await c.getUrl(Uri.parse('https://mp3quran.net/api/v3/reciters?language=ar'))).close();
      final body = await r.transform(utf8.decoder).join();
      final list = jsonDecode(body)['reciters'] as List;
      await prefs.setString('reciters', body);
      return list;
    } catch (_) {
      final old = prefs.getString('reciters');
      if (old == null) rethrow;
      return jsonDecode(old)['reciters'] as List;
    } finally {
      c.close();
    }
  }

  @override
  Widget build(BuildContext context) => page(
      'القراء',
      FutureBuilder(
          future: data,
          builder: (_, s) {
            if (s.hasError) return Center(child: Text(tl('اتصل بالإنترنت لتحميل قائمة القراء')));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final fav = prefs.getStringList('favq') ?? [];
            final l = s.data!.where((r) => bare('${r['name']}').contains(bare(q))).toList()
              ..sort((a, b) {
                final f = (fav.contains('${b['id']}') ? 1 : 0) - (fav.contains('${a['id']}') ? 1 : 0);
                return f != 0 ? f : bare('${a['name']}').compareTo(bare('${b['name']}'));
              });
            return Column(children: [
              TextField(decoration: InputDecoration(labelText: 'ابحث بين ${s.data!.length} قارئ'), onChanged: (v) => setState(() => q = v)),
              if (bare('أحمد كاسب').contains(bare(q))) ListTile(leading: const Icon(Icons.mic), title: Text(tl('أحمد كاسب')), onTap: () => open(context, const Kaseb())),
              for (final n in archiveReciters.keys)
                if (bare(n).contains(bare(q))) ListTile(leading: const Icon(Icons.mic), title: Text(n), onTap: () => open(context, ArchiveReciter(n))),
              Expanded(
                  child: ListView.builder(
                      itemCount: l.length,
                      itemBuilder: (_, i) {
                        final id = '${l[i]['id']}';
                        return ExpansionTile(
                          leading: IconButton(
                              icon: Icon(fav.contains(id) ? Icons.star : Icons.star_border),
                              onPressed: () async {
                                fav.contains(id) ? fav.remove(id) : fav.add(id);
                                await prefs.setStringList('favq', fav);
                                setState(() {});
                              }),
                          title: Text(l[i]['name']),
                          children: [
                            for (final m in l[i]['moshaf'])
                              ListTile(title: Text(m['name']), onTap: () => open(context, Player(l[i]['name'], m)))
                          ],
                        );
                      })),
            ]);
          }));
}

class Player extends StatefulWidget {
  final String name;
  final Map moshaf;
  const Player(this.name, this.moshaf, {super.key});
  @override
  State<Player> createState() => _PlayerState();
}

// مشغل واحد يستمر في الخلفية
final quranPlayer = AudioPlayer();

class _PlayerState extends State<Player> {
  int? loading;
  String? dir;
  List? quran;
  @override
  void initState() {
    super.initState();
    voiceDir().then((d) {
      if (mounted) setState(() => dir = d);
    });
    asset('quran').then((q) {
      if (mounted) setState(() => quran = q);
    });
  }

  File local(int i) => File('$dir/m${widget.moshaf['id']}_$i.mp3');
  String url(int i) => '${widget.moshaf['server']}${'$i'.padLeft(3, '0')}.mp3';
  late final ids = '${widget.moshaf['surah_list']}'.split(',').map(int.parse).toList();

  Future<void> play(int k) async {
    try {
      final list = ConcatenatingAudioSource(children: [
        for (final i in ids)
          AudioSource.uri(dir != null && local(i).existsSync() ? Uri.file(local(i).path) : Uri.parse(url(i)),
              tag: MediaItem(id: '${widget.moshaf['id']}_$i', title: 'سورة ${quran![i - 1]['name']}', artist: widget.name))
      ]);
      await quranPlayer.setAudioSource(list, initialIndex: k);
      await quranPlayer.play();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tl('تعذر التشغيل، تأكد من الإنترنت'))));
    }
  }

  Future<void> download(int i) async {
    if (dir == null || loading != null) return;
    setState(() => loading = i);
    final c = HttpClient(), target = local(i), part = File('${target.path}.part');
    try {
      final r = await (await c.getUrl(Uri.parse(url(i)))).close();
      if (r.statusCode != 200) throw Exception();
      await r.pipe(part.openWrite());
      await part.rename(target.path);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tl('فشل التحميل'))));
    } finally {
      c.close();
      if (mounted) setState(() => loading = null);
    }
  }

  Widget controls() => StreamBuilder(
      stream: quranPlayer.playerStateStream,
      builder: (_, __) => StatefulBuilder(
          builder: (_, update) => SafeArea(
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  IconButton(icon: const Icon(Icons.skip_previous), onPressed: quranPlayer.seekToPrevious),
                  IconButton(
                      iconSize: 40,
                      icon: Icon(quranPlayer.playing ? Icons.pause_circle : Icons.play_circle),
                      onPressed: () => quranPlayer.playing ? quranPlayer.pause() : quranPlayer.play()),
                  IconButton(icon: const Icon(Icons.skip_next), onPressed: quranPlayer.seekToNext),
                  IconButton(
                      icon: Icon(quranPlayer.loopMode == LoopMode.one ? Icons.repeat_one_on : Icons.repeat_one),
                      onPressed: () async {
                        await quranPlayer.setLoopMode(quranPlayer.loopMode == LoopMode.one ? LoopMode.off : LoopMode.one);
                        update(() {});
                      }),
                  TextButton(
                      onPressed: () async {
                        final s = quranPlayer.speed >= 1.5 ? 0.75 : quranPlayer.speed + 0.25;
                        await quranPlayer.setSpeed(s);
                        update(() {});
                      },
                      child: Text('${quranPlayer.speed}x')),
                ]),
              )));

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      bottomNavigationBar: controls(),
      body: quran == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: ids.length,
              itemBuilder: (_, k) {
                final i = ids[k];
                return ListTile(
                    leading: const Icon(Icons.play_arrow),
                    title: Text('سورة ${quran![i - 1]['name']}'),
                    trailing: loading == i
                        ? const CircularProgressIndicator()
                        : IconButton(icon: Icon(dir != null && local(i).existsSync() ? Icons.download_done : Icons.download), onPressed: () => download(i)),
                    onTap: () => play(k));
              }));
}

class Sebha extends StatefulWidget {
  const Sebha({super.key});
  @override
  State<Sebha> createState() => _SebhaState();
}

class _SebhaState extends State<Sebha> {
  static const base = [
    'سبحان الله', 'الحمد لله', 'الله أكبر', 'لا إله إلا الله', 'أستغفر الله', 'سبحان الله وبحمده', 'سبحان الله العظيم',
    'لا حول ولا قوة إلا بالله', 'أستغفر الله وأتوب إليه', 'اللهم صل وسلم على نبينا محمد',
    'اللهم صل على محمد وعلى آل محمد كما صليت على إبراهيم وعلى آل إبراهيم إنك حميد مجيد، اللهم بارك على محمد وعلى آل محمد كما باركت على إبراهيم وعلى آل إبراهيم إنك حميد مجيد',
    'حسبنا الله ونعم الوكيل', 'رب اغفر لي وتب علي', 'لا إله إلا أنت سبحانك إني كنت من الظالمين',
    'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير', 'اللهم إنك عفو تحب العفو فاعف عني',
    'يا حي يا قيوم برحمتك أستغيث',
  ];
  late String z = base.first;
  int get n => prefs.getInt('t_$z') ?? 0;
  Future<void> set(int v) async {
    await prefs.setInt('t_$z', v);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final all = {...base, ...prefs.getStringList('zk') ?? <String>[]}.toList();
    final style = prefs.getInt('sebha') ?? 3;
    final color = Theme.of(context).colorScheme.primary;
    return page(
        'المسبحة',
        ListView(padding: const EdgeInsets.all(16), children: [
          DropdownButton<String>(isExpanded: true, value: z, items: [for (final x in all) DropdownMenuItem(value: x, child: Text(x, overflow: TextOverflow.ellipsis))], onChanged: (v) => setState(() => z = v!)),
          Text(z, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22)),
          FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(tl('أضف ذكرك الخاص')),
              onPressed: () async {
                final v = await ask(context, 'اكتب الذكر');
                if (v == null) return;
                await prefs.setStringList('zk', [...prefs.getStringList('zk') ?? [], v]);
                setState(() => z = v);
              }),
          SegmentedButton<int>(
              segments: [ButtonSegment(value: 0, label: Text(tl('إلكترونية'))), ButtonSegment(value: 1, label: Text(tl('حبات'))), ButtonSegment(value: 2, label: Text(tl('مزخرفة'))), ButtonSegment(value: 3, label: Text(tl('خيط')))],
              selected: {style},
              onSelectionChanged: (v) async {
                await prefs.setInt('sebha', v.first);
                setState(() {});
              }),
          const SizedBox(height: 20),
          GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) > 0) {
                  SystemSound.play(SystemSoundType.click);
                  HapticFeedback.lightImpact();
                  set(n + 1);
                }
              },
              onTap: () {
                SystemSound.play(SystemSoundType.click);
                HapticFeedback.mediumImpact();
                set(n + 1);
              },
              child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 340),
                  alignment: Alignment.center,
                  child: style == 3 ? Strand(n) : style == 1 ? Beads(n) : sebhaFace(style, n))),
          Text('العدد: $n  •  المتبقي: ${(prefs.getInt('goal') ?? 33) - n % (prefs.getInt('goal') ?? 33)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22)),
          Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
            for (final g in [33, 100, 1000])
              ChoiceChip(label: Text('$g'), selected: (prefs.getInt('goal') ?? 33) == g, onSelected: (_) async { await prefs.setInt('goal', g); setState(() {}); })
          ]),
          OutlinedButton.icon(onPressed: () => set(0), icon: const Icon(Icons.restart_alt), label: Text(tl('تصفير العداد'))),
        ]));
  }
}

class Calendar extends StatefulWidget {
  const Calendar({super.key});
  @override
  State<Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  static const months = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];
  static const week = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  DateTime selected = DateUtils.dateOnly(DateTime.now());
  void move(int m) => setState(() => selected = DateTime(selected.year, selected.month + m, 1));
  String key(DateTime d) => 'ev_${d.year}-${d.month}-${d.day}';
  String hijri(DateTime d) {
    final h = HijriCalendar.fromDate(d);
    return '${h.hDay} ${months[h.hMonth - 1]} ${h.hYear} هـ';
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(selected.year, selected.month, 1);
    final blank = first.weekday % 7, days = DateUtils.getDaysInMonth(selected.year, selected.month);
    final today = DateUtils.dateOnly(DateTime.now()), event = prefs.getString(key(selected));
    return page(
        'التقويم',
        ListView(padding: const EdgeInsets.all(12), children: [
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Text('${selected == today ? 'اليوم ' : ''}${week[selected.weekday - 1]}\n${hijri(selected)}\n${selected.day}/${selected.month}/${selected.year} م', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22)))),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            TextButton(onPressed: () => move(-12), child: Text(tl('سنة -'))),
            TextButton(onPressed: () => move(-1), child: Text(tl('شهر -'))),
            TextButton(onPressed: () => setState(() => selected = today), child: Text(tl('اليوم'))),
            TextButton(onPressed: () => move(1), child: Text(tl('شهر +'))),
            TextButton(onPressed: () => move(12), child: Text(tl('سنة +'))),
          ]),
          Text('${selected.month}/${selected.year}', textAlign: TextAlign.center),
          GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: [
            for (final d in ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س']) Center(child: Text(d)),
            for (var i = 0; i < blank; i++) const SizedBox(),
            for (var n = 1; n <= days; n++)
              () {
                final d = DateTime(selected.year, selected.month, n);
                return InkWell(
                    onTap: () => setState(() => selected = d),
                    child: Container(
                        margin: const EdgeInsets.all(2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: d == selected ? const Color(0x66D4AF5A) : null, border: d == today ? Border.all(color: const Color(0xFFD4AF5A), width: 2) : null),
                        child: Text(prefs.getString(key(d)) == null ? '$n' : '$n•')));
              }(),
          ]),
          if (event != null) ListTile(title: Text(event), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { await prefs.remove(key(selected)); setState(() {}); })),
          FilledButton(
              onPressed: () async {
                final v = await ask(context, 'اسم المناسبة');
                if (v != null) await prefs.setString(key(selected), v);
                setState(() {});
              },
              child: Text(tl('أضف مناسبة لهذا اليوم'))),
        ]));
  }
}

class Ahkam extends StatelessWidget {
  const Ahkam({super.key});
  static const topics = {
    'كيفية الوضوء': 'النية والتسمية، غسل الكفين ثلاثًا، المضمضة والاستنشاق، غسل الوجه، ثم اليدين إلى المرفقين، مسح الرأس والأذنين، ثم غسل الرجلين إلى الكعبين (صفته في حديث عثمان، متفق عليه).',
    'أحكام النجاسات': 'تجب إزالة النجاسة عن البدن والثوب ومكان الصلاة، ومنها البول والغائط والدم المسفوح، وتزال بالماء الطهور.',
    'واجبات الصلاة عند الحنابلة': 'تكبيرات الانتقال، وتسبيح الركوع والسجود، والتسميع والتحميد، ورب اغفر لي بين السجدتين، والتشهد الأول وجلوسه.',
    'سنن الصلاة': 'دعاء الاستفتاح، ورفع اليدين، ووضع اليمنى على اليسرى، وقراءة ما تيسر بعد الفاتحة، على خلاف بين المذاهب في بعضها.',
    'الجمع بين الصلاتين': 'يجوز بين الظهر والعصر وبين المغرب والعشاء لعذر كالسفر عند الجمهور. والحنفية لا يجيزونه إلا بعرفة ومزدلفة.',
    'عقوق الوالدين': 'من أكبر الكبائر (متفق عليه)، وقد نهى الله عن قول أف لهما (الإسراء 23).',
    'آداب التعامل': '«لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه» متفق عليه.',
    'فضل الذكر': 'قال تعالى: فاذكروني أذكركم (البقرة 152). و«كلمتان خفيفتان على اللسان ثقيلتان في الميزان» متفق عليه.',
    'فضل الصلاة على النبي': '«من صلى علي صلاة صلى الله عليه بها عشرًا» رواه مسلم.',
    'فضل قراءة القرآن': '«خيركم من تعلم القرآن وعلمه» رواه البخاري.',
    'فضل الدعاء': 'قال تعالى: ادعوني أستجب لكم (غافر 60).',
    'أهمية الماء': 'قال تعالى: وجعلنا من الماء كل شيء حي (الأنبياء 30)، ونهى عن الإسراف (الأعراف 31).',
    'سنن الوضوء': 'التسمية (سنة عند الجمهور وواجبة عند الحنابلة)، والسواك، وغسل الكفين، والتثليث، والتيامن. والمضمضة والاستنشاق سنة عند الجمهور وواجبان عند الحنابلة.',
    'نواقض الوضوء': 'اتفقوا على الخارج من السبيلين وزوال العقل. والنوم المستغرق ناقض في الجملة. واختلفوا في مس الفرج ولمس المرأة، وينفرد الحنابلة بالنقض بأكل لحم الإبل.',
    'موجبات الغسل': 'خروج المني بشهوة، والجماع، وانقطاع الحيض والنفاس، وموت المسلم غير الشهيد. ويجب عند المالكية والحنابلة على من أسلم، على تفصيل بينهم.',
    'صفة الغسل': 'النية، وغسل اليدين والفرج، ثم الوضوء، ثم إفاضة الماء على الرأس ثم سائر البدن. ثبتت عن عائشة وميمونة في الصحيحين.',
    'التيمم': 'عند فقد الماء أو العجز عن استعماله (المائدة 6). الحنفية والشافعية: ضربتان للوجه واليدين إلى المرفقين. المالكية والحنابلة: الفرض ضربة للوجه والكفين.',
    'المسح على الخفين': 'للمقيم يوم وليلة وللمسافر ثلاثة أيام (رواه مسلم). ولا توقيت عند المالكية في المشهور.',
    'أحكام المياه': 'الماء الباقي على خلقته طهور. وما غيرت النجاسة لونه أو طعمه أو ريحه فهو نجس بالإجماع.',
    'شروط الصلاة': 'الإسلام والعقل والتمييز، ودخول الوقت، والطهارة من الحدث والنجس، وستر العورة، واستقبال القبلة، والنية.',
    'أركان الصلاة': 'تكبيرة الإحرام، والقيام في الفرض للقادر، والقراءة، والركوع، والسجود، والقعود الأخير. والفاتحة ركن عند الجمهور وواجبة عند الحنفية. والسلام ركن عند الجمهور وواجب عند الحنفية.',
    'مبطلات الصلاة': 'الكلام عمدًا، والأكل والشرب، والحركة الكثيرة المتوالية لغير ضرورة، والحدث، وترك ركن أو شرط، والقهقهة.',
    'سجود السهو': 'للزيادة أو النقص أو الشك. محله بعد السلام عند الحنفية، وقبله عند الشافعية. المالكية: للنقص قبله وللزيادة بعده. الحنابلة: الأصل قبله مع مواضع بعده.',
    'صلاة الجماعة': 'سنة مؤكدة عند المالكية، وسنة مؤكدة أو واجبة عند الحنفية، وفرض كفاية عند الشافعية، وواجبة على الرجال عند الحنابلة. وفضلها سبع وعشرون درجة (متفق عليه).',
    'صلاة الجمعة': 'فرض على الرجل البالغ المقيم القادر (الجمعة 9)، ركعتان بعد خطبتين. ولا تجب على المرأة والمريض والمسافر.',
    'صلاة المسافر': 'تقصر الرباعية إلى ركعتين (النساء 101). المسافة عند الجمهور نحو 80 كم، وقدرها الحنفية بمسيرة ثلاثة أيام، والقصر عندهم واجب.',
    'صلاة الوتر': 'واجب عند أبي حنيفة، وسنة مؤكدة عند الجمهور. ووقته من بعد العشاء إلى الفجر.',
    'قيام الليل': 'سنة. قال ﷺ: «أفضل الصلاة بعد الفريضة صلاة الليل» رواه مسلم.',
    'سجود التلاوة': 'واجب عند الحنفية، وسنة عند الجمهور.',
    'أعذار الفطر في رمضان': 'المرض والسفر وعليهما القضاء، والعاجز عجزًا دائمًا يطعم (البقرة 184-185). والحائض والنفساء تفطران وتقضيان.',
    'مفطرات الصيام': 'الأكل والشرب والجماع عمدًا. ومن أكل أو شرب ناسيًا فليتم صومه (متفق عليه)، وعليه القضاء عند المالكية في الفرض.',
    'غض البصر': 'واجب على الرجال والنساء (النور 30-31).',
    'الخلوة بالأجنبية': 'محرمة. قال ﷺ: «لا يخلون رجل بامرأة إلا ومعها ذو محرم» متفق عليه.',
    'صلة الرحم': 'واجبة. «من أحب أن يبسط له في رزقه وينسأ له في أثره فليصل رحمه» متفق عليه.',
    'حقوق الجار': '«ما زال جبريل يوصيني بالجار حتى ظننت أنه سيورثه» متفق عليه.',
    'حقوق الزوجين': 'المعاشرة بالمعروف (النساء 19)، ولكل منهما حق على الآخر (البقرة 228).',
    'البيع والشراء': 'الأصل فيه الحل (البقرة 275)، بشرط التراضي والبعد عن الغش والغرر.',
    'الربا': 'محرم من الكبائر (البقرة 275-279). ولعن النبي ﷺ آكله وموكله (رواه مسلم).',
    'الأمانة': 'أداؤها واجب (النساء 58).',
    'الغيبة': 'محرمة (الحجرات 12). وهي ذكرك أخاك بما يكره (رواه مسلم).',
    'النميمة': 'محرمة. «لا يدخل الجنة نمام» رواه مسلم.',
    'الكذب': 'محرم. «عليكم بالصدق... وإياكم والكذب» متفق عليه.',
    'الحسد': 'محرم. «لا تحاسدوا» رواه مسلم.',
    'الظلم': 'محرم. «الظلم ظلمات يوم القيامة» متفق عليه.',
    'فضل التوبة': 'قال تعالى في الزمر 53 بالنهي عن القنوط من رحمة الله.',
    'فضل الصدقة': 'مضاعفة الأجر (البقرة 261).',
    'الصبر والشكر': '«عجبًا لأمر المؤمن إن أمره كله خير» رواه مسلم.',
    'التوكل على الله': 'من توكل على الله كفاه (الطلاق 3).',
    'فروض الوضوء في المذاهب الأربعة': 'الدليل: المائدة 6.\n\nالحنفية أربعة: غسل الوجه، واليدين مع المرفقين، ومسح ربع الرأس، وغسل الرجلين مع الكعبين.\n\nالمالكية سبعة: النية، وغسل الوجه، واليدين، ومسح جميع الرأس، وغسل الرجلين، والدلك، والموالاة.\n\nالشافعية ستة: النية، وغسل الوجه، واليدين، ومسح بعض الرأس، وغسل الرجلين، والترتيب.\n\nالحنابلة ستة: غسل الوجه ومنه المضمضة والاستنشاق، واليدين، ومسح الرأس ومنه الأذنان، وغسل الرجلين، والترتيب، والموالاة. والنية عندهم شرط.',
    'مصافحة المرأة الأجنبية': 'تحرم مصافحة الرجل للمرأة الأجنبية الشابة في المذاهب الأربعة. وفي مصافحة العجوز التي لا تُشتهى تفصيل، فأجازها الحنفية والحنابلة في الجملة.\n\nالدليل: قول النبي ﷺ: «إني لا أصافح النساء» رواه النسائي وابن ماجه، وصححه الألباني.',
    'فضل الاستغفار': 'قال تعالى: سورة نوح الآيات 10 إلى 12.\n\nوقال النبي ﷺ: «والله إني لأستغفر الله وأتوب إليه في اليوم أكثر من سبعين مرة» رواه البخاري.',
    'بر الوالدين': 'الحكم: واجب، وعقوقهما من الكبائر.\n\nالدليل: الإسراء 23، وحديث «ألا أنبئكم بأكبر الكبائر... الإشراك بالله وعقوق الوالدين» متفق عليه.',
    'الصلاة على النبي يوم الجمعة': 'قال ﷺ: «إن من أفضل أيامكم يوم الجمعة... فأكثروا علي من الصلاة فيه» رواه أبو داود، وصححه الألباني.',
  };
  @override
  Widget build(BuildContext context) {
    var q = '';
    return page(
        'الأحكام (${topics.length} موضوعًا)',
        StatefulBuilder(
            builder: (_, update) => ListView(children: [
                  TextField(decoration: InputDecoration(labelText: tl('ابحث في الأحكام')), onChanged: (v) => update(() => q = v.trim())),
                  Padding(padding: EdgeInsets.all(12), child: Text(tl('للمسائل الخاصة اسأل أهل العلم المختصين.'))),
                  for (final e in topics.entries.where((e) => e.key.contains(q) || e.value.contains(q)))
                    ExpansionTile(key: ValueKey(e.key), title: Text(e.key), children: [Padding(padding: const EdgeInsets.all(14), child: SelectableText(e.value, style: const TextStyle(height: 2)))])
                ])));
  }
}

String _dq = '';

class Duas extends StatelessWidget {
  const Duas({super.key});
  @override
  Widget build(BuildContext context) => page(
      'الأدعية',
      FutureBuilder(
          future: asset('azkars'),
          builder: (_, s) => !s.hasData
              ? const Center(child: CircularProgressIndicator())
              : StatefulBuilder(builder: (context, set) {
                  return ListView(children: [
                    TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), labelText: tl('ابحث في الأدعية')), onChanged: (v) => set(() => _dq = v.trim())),
                    Card(child: ListTile(title: Text(tl('أدعية القرآن الكريم')), onTap: () => open(context, const QuranDuas()))),
                    for (final e in (s.data as Map).entries.where((e) => ('${e.key}'.contains('دعاء') || '${e.key}'.contains('أدعية')) && '${e.key}'.contains(_dq)))
                      ListTile(title: Text(e.key), onTap: () => open(context, ZekrPage(e.key, flatten(e.value).toList())))
                  ]);
                })));
}

class Wirds extends StatefulWidget {
  const Wirds({super.key});
  @override
  State<Wirds> createState() => _WirdsState();
}

class _WirdsState extends State<Wirds> {
  @override
  Widget build(BuildContext context) {
    final list = prefs.getStringList('wirds') ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(tl('أورادي')), actions: [
        IconButton(
            icon: Icon(prefs.getInt('wirdAt') == null ? Icons.alarm_add : Icons.alarm_on),
            onPressed: () async {
              if (prefs.getInt('wirdAt') != null) {
                await scheduleWird(null);
              } else {
                final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 8, minute: 0));
                if (t != null) await scheduleWird(t.hour * 60 + t.minute);
              }
              if (mounted) setState(() {});
            })
      ]),
      floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.add),
          onPressed: () async {
            final v = await ask(context, 'اسم الورد');
            if (v == null || list.contains(v)) return;
            await prefs.setStringList('wirds', [...list, v]);
            setState(() {});
          }),
      body: ListView(children: [
        for (final w in list)
          ListTile(
              title: Text(w),
              subtitle: Text('صفحة ${(prefs.getInt('w_$w') ?? 0) + 1} من 604'),
              trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await prefs.remove('w_$w');
                    await prefs.setStringList('wirds', list..remove(w));
                    setState(() {});
                  }),
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => Mushaf(wird: w)));
                setState(() {});
              })
      ]),
    );
  }
}

Future<String> voiceDir() async {
  try {
    final d = Directory("/storage/emulated/0/Download/Rafiq's voice");
    await d.create(recursive: true);
    return d.path;
  } catch (_) {
    return (await getApplicationDocumentsDirectory()).path;
  }
}
