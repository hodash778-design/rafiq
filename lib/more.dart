import 'lang.dart';
import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
import 'library.dart';
import 'plus.dart';

const ui = {
  'ar': ['العربية', 'القرآن', 'الأذكار', 'الصلاة والقبلة', 'السبحة', 'الأحاديث', 'أسماء الله الحسنى', 'التقويم', 'استماع القرآن', 'بحث في القرآن', 'أرسل رأيك'],
  'en': ['English', 'Quran', 'Adhkar', 'Prayer & Qibla', 'Tasbih', 'Hadith', 'Names of Allah', 'Calendar', 'Listen', 'Search Quran', 'Feedback'],
  'fr': ['Français', 'Coran', 'Invocations', 'Prière et Qibla', 'Chapelet', 'Hadiths', 'Noms d’Allah', 'Calendrier', 'Écouter', 'Chercher', 'Votre avis'],
  'es': ['Español', 'Corán', 'Súplicas', 'Oración y Qibla', 'Tasbih', 'Hadices', 'Nombres de Alá', 'Calendario', 'Escuchar', 'Buscar', 'Opinión'],
  'de': ['Deutsch', 'Koran', 'Gedenken', 'Gebet & Qibla', 'Tasbih', 'Hadithe', 'Namen Allahs', 'Kalender', 'Anhören', 'Suchen', 'Feedback'],
  'id': ['Indonesia', 'Al-Quran', 'Dzikir', 'Salat & Kiblat', 'Tasbih', 'Hadis', 'Asmaul Husna', 'Kalender', 'Dengarkan', 'Cari', 'Masukan'],
  'tr': ['Türkçe', 'Kuran', 'Zikirler', 'Namaz ve Kıble', 'Tesbih', 'Hadisler', 'Esmaül Hüsna', 'Takvim', 'Dinle', 'Ara', 'Görüş'],
  'ru': ['Русский', 'Коран', 'Азкары', 'Намаз и Кибла', 'Тасбих', 'Хадисы', 'Имена Аллаха', 'Календарь', 'Слушать', 'Поиск', 'Отзыв'],
  'ur': ['اردو', 'قرآن', 'اذکار', 'نماز اور قبلہ', 'تسبیح', 'احادیث', 'اسماء الحسنیٰ', 'تقویم', 'سنیں', 'تلاش', 'رائے'],
  'bn': ['বাংলা', 'কুরআন', 'যিকির', 'নামাজ ও কিবলা', 'তাসবিহ', 'হাদিস', 'আল্লাহর নাম', 'ক্যালেন্ডার', 'শুনুন', 'অনুসন্ধান', 'মতামত'],
  'zh': ['中文', '古兰经', '记主词', '礼拜与朝向', '赞珠', '圣训', '真主的美名', '日历', '收听', '搜索', '反馈'],
  'sv': ['Svenska', 'Koranen', 'Dhikr', 'Bön & Qibla', 'Tasbih', 'Hadith', 'Allahs namn', 'Kalender', 'Lyssna', 'Sök', 'Feedback'],
};
String t(int i) => ui[prefs.getString('ui') ?? 'ar']![i];

void feedback() => launchUrl(
    Uri.https('wa.me', '/201515899723', {'text': 'رأيي في تطبيق رفيق المسلم: '}),
    mode: LaunchMode.externalApplication);

Future<dynamic> asset(String n) async => jsonDecode(await rootBundle.loadString('assets/$n.json'));

Widget page(String title, Widget body) => Scaffold(appBar: AppBar(title: Text(tl(title))), body: body);

Widget loaded(String n, Widget Function(List) build) => FutureBuilder(
    future: asset(n),
    builder: (_, s) => s.hasData ? build(s.data as List) : const Center(child: CircularProgressIndicator()));

class HadithPage extends StatelessWidget {
  const HadithPage({super.key});
  @override
  Widget build(BuildContext context) => page(
      t(5),
      ListView(children: [
        for (final (name, file) in [('الأربعون النووية', 'nawawi'), ('صحيح البخاري', 'bukhari'), ('صحيح مسلم', 'muslim'), ('مسند أحمد (مختارات)', 'ahmad'), ('رياض الصالحين', 'riyad'), ('الأدب المفرد', 'adab'), ('سنن أبي داود', 'abudawud'), ('جامع الترمذي', 'tirmidhi'), ('سنن النسائي', 'nasai'), ('سنن ابن ماجه', 'ibnmajah'), ('موطأ مالك', 'malik')])
          ListTile(title: Text(name), onTap: () => open(context, HadithBook(name, file))),
      ]));
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchState();
}

class _SearchState extends State<SearchPage> {
  String q = '';
  final data = Future.wait([asset('simple'), asset('quran')]);
  String norm(String s) => s
      .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا');
  @override
  Widget build(BuildContext context) => page(
      t(9),
      FutureBuilder(
          future: data,
          builder: (_, s) {
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final found = q.length < 2 ? [] : (s.data![0] as List).where((v) => norm(v[2]).contains(norm(q))).toList();
            return Column(children: [
              TextField(onChanged: (v) => setState(() => q = v.trim())),
              Text('${found.length}'),
              Expanded(
                  child: ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (_, i) => ListTile(
                          title: Text(found[i][2]),
                          subtitle: Text('سورة ${s.data![1][found[i][0] - 1]['name']} - آية ${found[i][1]}')))),
            ]);
          }));
}

class ListenPage extends StatefulWidget {
  const ListenPage({super.key});
  @override
  State<ListenPage> createState() => _ListenState();
}

class _ListenState extends State<ListenPage> {
  static const readers = {
    'مشاري العفاسي': 'server8.mp3quran.net/afs',
    'عبد الباسط': 'server7.mp3quran.net/basit',
    'الحصري': 'server13.mp3quran.net/husr',
    'المنشاوي': 'server10.mp3quran.net/minsh',
  };
  final player = AudioPlayer();
  String reader = readers.values.first;
  int? playing;
  int? loading;
  String? dir;
  @override
  void initState() {
    super.initState();
    getApplicationDocumentsDirectory().then((d) {
      if (mounted) setState(() => dir = d.path);
    });
  }

  File local(int i) => File('$dir/${reader.split('/').last}_$i.mp3');

  Future<void> download(int i) async {
    if (dir == null || loading != null) return;
    setState(() => loading = i);
    final target = local(i), part = File('${target.path}.part'), client = HttpClient();
    try {
      final r = await (await client.getUrl(Uri.parse('https://$reader/${'$i'.padLeft(3, '0')}.mp3'))).close();
      if (r.statusCode != 200) throw Exception('http');
      await r.pipe(part.openWrite());
      await part.rename(target.path);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tl('فشل التحميل'))));
    } finally {
      client.close();
      if (mounted) setState(() => loading = null);
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> toggle(int i) async {
    try {
      if (playing == i) {
        await player.stop();
        setState(() => playing = null);
      } else {
        setState(() => playing = i);
        await player.play(dir != null && local(i).existsSync()
            ? DeviceFileSource(local(i).path)
            : UrlSource('https://$reader/${'$i'.padLeft(3, '0')}.mp3'));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => playing = null);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tl('تعذر التشغيل، تأكد من الإنترنت'))));
    }
  }

  @override
  Widget build(BuildContext context) => page(
      t(8),
      loaded('quran', (l) => Column(children: [
            DropdownButton<String>(
                value: reader,
                items: [for (final e in readers.entries) DropdownMenuItem(value: e.value, child: Text(e.key))],
                onChanged: (v) {
                  player.stop();
                  setState(() {
                    reader = v!;
                    playing = null;
                  });
                }),
            Expanded(
                child: ListView.builder(
                    itemCount: l.length,
                    itemBuilder: (_, i) => ListTile(
                        leading: Icon(playing == i + 1 ? Icons.stop : Icons.play_arrow),
                        title: Text('سورة ${l[i]['name']}'),
                        trailing: loading == i + 1
                            ? const CircularProgressIndicator()
                            : IconButton(
                                icon: Icon(dir != null && local(i + 1).existsSync() ? Icons.download_done : Icons.download),
                                onPressed: () => download(i + 1)),
                        onTap: () => toggle(i + 1)))),
          ])));
}

String _q = '';

class NamesPage extends StatelessWidget {
  const NamesPage({super.key});
  static const names = 'الرحمن الرحيم الملك القدوس السلام المؤمن المهيمن العزيز الجبار المتكبر الخالق البارئ المصور الغفار القهار الوهاب الرزاق الفتاح العليم القابض الباسط الخافض الرافع المعز المذل السميع البصير الحكم العدل اللطيف الخبير الحليم العظيم الغفور الشكور العلي الكبير الحفيظ المقيت الحسيب الجليل الكريم الرقيب المجيب الواسع الحكيم الودود المجيد الباعث الشهيد الحق الوكيل القوي المتين الولي الحميد المحصي المبدئ المعيد المحيي المميت الحي القيوم الواجد الماجد الواحد الصمد القادر المقتدر المقدم المؤخر الأول الآخر الظاهر الباطن الوالي المتعالي البر التواب المنتقم العفو الرؤوف مالك_الملك ذو_الجلال_والإكرام المقسط الجامع الغني المغني المانع الضار النافع النور الهادي البديع الباقي الوارث الرشيد الصبور';
  @override
  Widget build(BuildContext context) => page(
      t(6),
      StatefulBuilder(builder: (context, set) {
        return Column(children: [
          TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), labelText: tl('ابحث عن اسم')), onChanged: (v) => set(() => _q = v.trim())),
          Expanded(
              child: GridView.count(crossAxisCount: 3, childAspectRatio: 1.6, children: [
            for (final n in names.split(' '))
              if (n.replaceAll('_', ' ').contains(_q)) Card(child: Center(child: Text(n.replaceAll('_', ' '), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18))))
          ])),
        ]);
      }));
}

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});
  @override
  Widget build(BuildContext context) {
    const months = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];
    final h = HijriCalendar.now(), now = DateTime.now();
    final events = [('رمضان', 9, 1), ('عيد الفطر', 10, 1), ('يوم عرفة', 12, 9), ('عيد الأضحى', 12, 10), ('رأس السنة الهجرية', 1, 1), ('عاشوراء', 1, 10)];
    final list = [
      for (final (name, m, d) in events)
        () {
          var date = HijriCalendar().hijriToGregorian(h.hYear, m, d);
          if (date.isBefore(DateTime(now.year, now.month, now.day))) {
            date = HijriCalendar().hijriToGregorian(h.hYear + 1, m, d);
          }
          return (name, date);
        }()
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return page(
        t(7),
        ListView(padding: const EdgeInsets.all(16), children: [
          Text('${h.hDay} ${months[h.hMonth - 1]} ${h.hYear} هـ\n${now.day}/${now.month}/${now.year} م', textAlign: TextAlign.center, style: const TextStyle(fontSize: 24)),
          for (final (name, date) in list)
            ListTile(title: Text(name), trailing: Text('${date.day}/${date.month}/${date.year}')),
          Text(tl('التواريخ حسابية وقد تختلف عن رؤية الهلال. الأيام البيض: 13 و14 و15 من كل شهر هجري.')),
        ]));
  }
}
