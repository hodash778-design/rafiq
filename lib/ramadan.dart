import 'dart:async';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
import 'hsearch.dart';

const _gold = Color(0xFFF2C14E);

String _today() => DateTime.now().toIso8601String().substring(0, 10);
void _share(String text) => launchUrl(Uri.https('wa.me', '/', {'text': text}), mode: LaunchMode.externalApplication);

PrayerTimes? _times(DateTime day) {
  final lat = prefs.getDouble('lat'), lng = prefs.getDouble('lng');
  if (lat == null || lng == null) return null;
  return PrayerTimes(Coordinates(lat, lng), DateComponents.from(day), CalculationMethod.egyptian.getParameters());
}

/// صفحة رمضانية: صورة في الخلفية وفوقها المحتوى
class Scene extends StatelessWidget {
  final String image, title;
  final List<Widget> children;
  const Scene(this.image, this.title, this.children, {super.key});
  @override
  Widget build(BuildContext context) => Theme(
        data: ThemeData.dark(useMaterial3: true).copyWith(
            cardTheme: CardThemeData(color: const Color(0xD0170A26), shape: RoundedRectangleBorder(side: const BorderSide(color: Color(0x66F2C14E)), borderRadius: BorderRadius.circular(18)))),
        child: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(backgroundColor: Colors.transparent, title: Text(title, style: const TextStyle(color: _gold))),
          body: Container(
            decoration: BoxDecoration(image: DecorationImage(image: AssetImage('assets/ramadan/$image.jpg'), fit: BoxFit.cover)),
            child: SafeArea(child: ListView(padding: const EdgeInsets.all(14), children: [const SizedBox(height: 150), ...children])),
          ),
        ),
      );
}

/// قائمة إنجاز تحفظ على الجهاز؛ daily تبدأ من جديد كل يوم
class Checks extends StatefulWidget {
  final String id;
  final List<String> items;
  final bool daily;
  const Checks(this.id, this.items, {this.daily = true, super.key});
  @override
  State<Checks> createState() => _ChecksState();
}

class _ChecksState extends State<Checks> {
  String get key => 'rm_${widget.id}${widget.daily ? '_${_today()}' : ''}';
  @override
  Widget build(BuildContext context) {
    final done = prefs.getStringList(key) ?? [];
    return Card(
        child: Column(children: [
      Padding(padding: const EdgeInsets.all(12), child: LinearProgressIndicator(value: done.length / widget.items.length, color: _gold, minHeight: 8)),
      Text('${done.length} من ${widget.items.length}'),
      for (final item in widget.items)
        CheckboxListTile(
            activeColor: _gold,
            title: Text(item),
            value: done.contains(item),
            onChanged: (v) async {
              v! ? done.add(item) : done.remove(item);
              await prefs.setStringList(key, done);
              setState(() {});
            }),
    ]));
  }
}

/// ملاحظات خاصة: دعواتي ودفتر التدبر
class Notes extends StatefulWidget {
  final String id, hint;
  const Notes(this.id, this.hint, {super.key});
  @override
  State<Notes> createState() => _NotesState();
}

class _NotesState extends State<Notes> {
  late final field = TextEditingController(text: prefs.getString('rm_${widget.id}') ?? '');
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(controller: field, maxLines: 6, decoration: InputDecoration(hintText: widget.hint, border: InputBorder.none), onChanged: (v) => prefs.setString('rm_${widget.id}', v))));
}

class Countdown extends StatefulWidget {
  const Countdown({super.key});
  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  late final Timer timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  @override
  void initState() {
    super.initState();
    timer.isActive;
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    var t = _times(now);
    if (t == null) return const Card(child: ListTile(title: Text('حدد محافظتك من الإعدادات لتظهر المواعيد')));
    var label = 'باقي على الفجر (الإمساك)';
    var target = t.fajr;
    if (now.isAfter(t.fajr)) {
      label = 'باقي على المغرب (الإفطار)';
      target = t.maghrib;
    }
    if (now.isAfter(t.maghrib)) {
      label = 'باقي على الفجر (الإمساك)';
      target = _times(now.add(const Duration(days: 1)))!.fajr;
    }
    final left = target.difference(now).toString().split('.').first;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [Text(left, style: const TextStyle(fontSize: 48, color: _gold)), Text(label)])));
  }
}

class Imsakiya extends StatelessWidget {
  const Imsakiya({super.key});
  @override
  Widget build(BuildContext context) {
    var day = DateTime.now();
    // أول يوم في رمضان القادم (أو الحالي) بالتقويم الحسابي
    while (HijriCalendar.fromDate(day).hMonth != 9) {
      day = day.add(const Duration(days: 1));
    }
    while (HijriCalendar.fromDate(day.subtract(const Duration(days: 1))).hMonth == 9) {
      day = day.subtract(const Duration(days: 1));
    }
    String at(DateTime t) => TimeOfDay.fromDateTime(t.toLocal()).format(context);
    final rows = <String>[];
    for (var i = 0; i < 30; i++) {
      final d = day.add(Duration(days: i));
      final t = _times(d);
      if (HijriCalendar.fromDate(d).hMonth != 9 || t == null) break;
      rows.add('${i + 1} رمضان (${d.day}/${d.month}) — الفجر ${at(t.fajr)} — المغرب ${at(t.maghrib)}');
    }
    return Scene('scroll', 'إمساكية الشهر', [
      if (rows.isEmpty) const Card(child: ListTile(title: Text('حدد محافظتك من الإعدادات أولًا'))),
      if (rows.isNotEmpty) FilledButton.icon(icon: const Icon(Icons.share), label: const Text('مشاركة واتساب'), onPressed: () => _share('إمساكية رمضان (حسابية)\n${rows.join('\n')}')),
      if (rows.isNotEmpty) Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(rows.join('\n'), style: const TextStyle(height: 2.2)))),
    ]);
  }
}

class Family extends StatelessWidget {
  const Family({super.key});
  @override
  Widget build(BuildContext context) {
    final names = TextEditingController(text: prefs.getString('rm_family') ?? '');
    return Scene('family', 'ختمة العيلة', [
      Card(child: Padding(padding: const EdgeInsets.all(12), child: TextField(controller: names, decoration: const InputDecoration(labelText: 'اكتب الأسماء وبينها فاصلة')))),
      FilledButton(
          onPressed: () {
            prefs.setString('rm_family', names.text);
            final list = names.text.split(RegExp('[،,]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
            if (list.isEmpty) return;
            _share('ختمة العيلة\n${[for (var j = 0; j < 30; j++) 'الجزء ${j + 1}: ${list[j % list.length]}'].join('\n')}');
          },
          child: const Text('وزّع الأجزاء وأرسلها')),
    ]);
  }
}

class Zakat extends StatefulWidget {
  const Zakat({super.key});
  @override
  State<Zakat> createState() => _ZakatState();
}

class _ZakatState extends State<Zakat> {
  double people = 0, value = 0, days = 0, meal = 0;
  Widget field(String label, void Function(double) set) => Padding(
      padding: const EdgeInsets.all(8),
      child: TextField(keyboardType: TextInputType.number, decoration: InputDecoration(labelText: label), onChanged: (v) => setState(() => set(double.tryParse(v) ?? 0))));
  @override
  Widget build(BuildContext context) => Scene('zakat', 'الزكاة والكفارات', [
        Card(child: Column(children: [
          field('عدد الأفراد', (v) => people = v),
          field('قيمة زكاة الفطر للفرد (من دار الإفتاء)', (v) => value = v),
          ListTile(title: Text('الإجمالي: ${(people * value).toStringAsFixed(0)} جنيه')),
        ])),
        Card(child: Column(children: [
          field('عدد أيام الفدية', (v) => days = v),
          field('قيمة إطعام مسكين (من دار الإفتاء)', (v) => meal = v),
          ListTile(title: Text('الإجمالي: ${(days * meal).toStringAsFixed(0)} جنيه'), subtitle: const Text('للحالات الخاصة اسأل دار الإفتاء')),
        ])),
      ]);
}

const _deeds = ['فطّر صائمًا', 'ساعد محتاجًا', 'تصدق ولو بالقليل', 'صِل رحمك', 'أدخل السرور على مسلم', 'ساعد والديك', 'سامح من أساء إليك'];

class Ramadan extends StatelessWidget {
  const Ramadan({super.key});
  @override
  Widget build(BuildContext context) {
    final deed = _deeds[DateTime.now().day % _deeds.length];
    final juz = [for (var i = 1; i <= 30; i++) 'الجزء $i'];
    Widget go(String title, IconData icon, Widget page) => Card(child: ListTile(leading: Icon(icon, color: _gold), title: Text(title), trailing: const Icon(Icons.chevron_left), onTap: () => open(context, page)));
    return Scene('street', 'رمضان كريم', [
      const Countdown(),
      Card(child: ListTile(leading: const Icon(Icons.favorite, color: _gold), title: const Text('عمل خير اليوم'), subtitle: Text(deed))),
      go('مهام اليوم', Icons.task_alt, const Scene('notebook', 'مهام اليوم', [Checks('tasks', ['الفجر', 'أذكار الصباح', 'الظهر', 'العصر', 'أذكار المساء', 'المغرب', 'العشاء', 'التراويح', 'ورد القرآن', 'صدقة', 'صلة رحم'])])),
      go('السحور والإفطار', Icons.restaurant, const Scene('suhoor', 'السحور والإفطار', [
        Countdown(),
        Checks('suhoor', ['تسحرت', 'شربت ماءً كافيًا', 'نويت الصيام']),
        Card(child: ListTile(title: Text('دعاء الإفطار'), subtitle: Text('ذهب الظمأ وابتلت العروق وثبت الأجر إن شاء الله (أبو داود)'))),
      ])),
      go('ختمة القرآن', Icons.menu_book, Scene('mushaf', 'ختمة القرآن', [Checks('khatma', juz, daily: false)])),
      go('التراويح والقيام', Icons.mosque, const Scene('taraweeh', 'التراويح والقيام', [
        Card(child: ListTile(title: Text('ضع موبايلك على الصامت في المسجد'))),
        Checks('night', ['ركعتان', '4 ركعات', '6 ركعات', '8 ركعات', 'الشفع', 'الوتر', 'دعاء القنوت']),
      ])),
      go('إمساكية الشهر', Icons.calendar_month, const Imsakiya()),
      go('مكتبة رمضان', Icons.local_library, Scene('library', 'مكتبة رمضان', [
        go('البحث في الأحاديث', Icons.search, const HadithSearch('الصيام')),
        for (final (name, link) in const [('أحاديث مشروحة: HadeethEnc', 'https://hadeethenc.com/ar'), ('فتاوى دار الإفتاء المصرية', 'https://www.dar-alifta.org'), ('بوابة الأزهر', 'https://www.azhar.eg'), ('القرآن والتفسير: Quran.com', 'https://quran.com/ar'), ('كتب الحديث: Sunnah.com', 'https://sunnah.com'), ('تلاوات: MP3Quran', 'https://www.mp3quran.net/ar')])
          Card(child: ListTile(title: Text(name), trailing: const Icon(Icons.open_in_new), onTap: () => launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication))),
      ])),
      go('الزكاة والكفارات', Icons.volunteer_activism, const Zakat()),
      go('العشر الأواخر', Icons.nights_stay, const Scene('night', 'العشر الأواخر', [
        Card(child: ListTile(title: Text('دعاء ليلة القدر'), subtitle: Text('اللهم إنك عفو تحب العفو فاعف عني (الترمذي)'))),
        Checks('lastten', ['قيام الليلة', 'قرآن', 'صدقة', 'دعاء', 'استغفار']),
      ])),
      go('ختمة العيلة', Icons.family_restroom, const Family()),
      go('رمضان الأطفال', Icons.child_care, const Scene('kids', 'رمضان الأطفال', [Checks('kids', ['⭐ صمت (ولو نصف يوم)', '⭐ صليت', '⭐ قرأت قرآنًا', '⭐ ساعدت أمي وأبي', '⭐ قلت كلمة طيبة'])])),
      go('دعواتي', Icons.volunteer_activism, const Scene('dawn', 'دعواتي', [Notes('duas', 'اكتب دعواتك، وتبقى على موبايلك فقط')])),
      go('دفتر التدبر', Icons.edit_note, const Scene('notebook', 'دفتر التدبر', [Notes('journal', 'آية أثرت فيك، وخاطرتك حولها')])),
      go('حصاد رمضان وليلة العيد', Icons.celebration, Scene('eid', 'حصاد رمضان', [
        Card(child: ListTile(title: const Text('الأجزاء المقروءة'), trailing: Text('${(prefs.getStringList('rm_khatma') ?? []).length} من 30'))),
        Card(child: ListTile(title: const Text('أيام سجلت فيها مهامك'), trailing: Text('${prefs.getKeys().where((k) => k.startsWith('rm_tasks_')).length}'))),
        const Card(child: ListTile(title: Text('لا تنس زكاة الفطر قبل صلاة العيد، وصيام ست من شوال'))),
        FilledButton(onPressed: () => _share('عيد فطر مبارك، تقبل الله منا ومنكم'), child: const Text('أرسل تهنئة العيد')),
      ])),
    ]);
  }
}
