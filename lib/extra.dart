import 'lang.dart';
import 'games.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
import 'more.dart';
import 'pro.dart';
import 'v14.dart';
import 'adhan_alerts.dart';
import 'reminders.dart';

final notes = FlutterLocalNotificationsPlugin();

Future<void> initNotes() => notes.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    onDidReceiveNotificationResponse: onReminder);

Future<bool> allowed() async =>
    await notes
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission() !=
    false;

Future<bool> salawat(bool on) async {
  await initNotes();
  await notes.cancel(1);
  await clear(200, 100);
  if (on) {
    if (!await allowed()) return false;
    final every = prefs.getInt('every') ?? 60, now = DateTime.now();
    // مواعيد ثابتة محسوبة من منتصف الليل، فلا يؤخرها فتح التطبيق
    final midnight = DateTime(now.year, now.month, now.day);
    var time = every > 0 ? midnight.add(Duration(minutes: (now.difference(midnight).inMinutes ~/ every + 1) * every)) : now;
    if (every == 0) {
      final m = prefs.getInt('salawatAt') ?? 600;
      time = DateTime(now.year, now.month, now.day, m ~/ 60, m % 60);
      if (!time.isAfter(now)) time = time.add(const Duration(days: 1));
    }
    for (var i = 0; i < (every == 0 ? 1 : (1440 ~/ every).clamp(1, 100)); i++) {
      await at(200 + i, time, 'صلِّ على النبي ﷺ', 'اللهم صل وسلم على نبينا محمد', 'salawat_voice', 'salawat', DateTimeComponents.time);
      time = time.add(Duration(minutes: every == 0 ? 1440 : every));
    }
  }
  await prefs.setBool('salawat', on);
  return true;
}

Future<void> attempt(BuildContext context, Future<bool> Function() run) async {
  String? error;
  try {
    if (!await run()) error = 'حدد موقعك من صفحة الصلاة واسمح بالإشعارات.';
  } catch (e) {
    error = 'خطأ، صوّر الرسالة: $e';
  }
  if (error != null && context.mounted) {
    showDialog(context: context, builder: (_) => AlertDialog(content: SingleChildScrollView(child: Text(error!))));
  }
}

class SideMenu extends StatefulWidget {
  const SideMenu({super.key});
  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu> {
  static const langs = {
    'ar': 'بدون', 'en': 'English', 'fr': 'Français', 'es': 'Español',
    'id': 'Indonesia', 'bn': 'বাংলা', 'ru': 'Русский', 'sv': 'Svenska',
    'tr': 'Türkçe', 'ur': 'اردو', 'zh': '中文'
  };
  final search = TextEditingController();
  void changed() {
    setState(() {});
    refresh.value++;
  }

  void google(String q) {
    if (q.trim().isEmpty) return;
    launchUrl(Uri.https('www.google.com', '/search', {'q': q}), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => Drawer(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextField(
            controller: search,
            onSubmitted: google,
            decoration: InputDecoration(
                labelText: tl('ابحث في جوجل'),
                suffixIcon: IconButton(icon: ShaderMask(shaderCallback: (r) => const SweepGradient(colors: [Colors.blue, Colors.green, Colors.amber, Colors.red, Colors.blue]).createShader(r), child: const Icon(Icons.travel_explore, color: Colors.white, size: 30)), onPressed: () => google(search.text))),
          ),
          SwitchListTile(
            title: Text(tl('تذكير الصلاة على النبي ﷺ')),
            value: prefs.getBool('salawat') ?? false,
            onChanged: (v) async {
              await prefs.setBool('salawat', v);
              if (mounted) setState(() {});
              var ok = false;
              if (context.mounted) await attempt(context, () async => ok = await salawat(v));
              if (v && !ok) await prefs.setBool('salawat', false);
              if (mounted) setState(() {});
            },
          ),
          DropdownButton<int>(
            isExpanded: true,
            value: prefs.getInt('every') ?? 60,
            items: [for (final (m, l) in [(60, 'كل ساعة'), (90, 'كل ساعة ونصف'), (120, 'كل ساعتين'), (180, 'كل 3 ساعات'), (0, 'مرة يوميًا في وقت أحدده'), (-1, 'مدة أحددها بالدقائق'), if (![-1, 0, 60, 90, 120, 180].contains(prefs.getInt('every') ?? 60)) (prefs.getInt('every')!, 'كل ${prefs.getInt('every')} دقيقة')]) DropdownMenuItem(value: m, child: Text(l))],
            onChanged: (v) async {
              var m = v!;
              if (m == -1) {
                final typed = int.tryParse(await ask(context, 'كل كم دقيقة؟ (15 أو أكثر)') ?? '');
                if (typed == null) return;
                m = typed < 15 ? 15 : typed;
              }
              await prefs.setInt('every', m);
              if (v == 0 && context.mounted) {
                final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 10, minute: 0));
                if (t != null) await prefs.setInt('salawatAt', t.hour * 60 + t.minute);
              }
              if (context.mounted && (prefs.getBool('salawat') ?? false)) await attempt(context, () => salawat(true));
              if (mounted) setState(() {});
            },
          ),
          ListTile(
            leading: const Icon(Icons.alarm_add),
            title: Text(tl('منبه صلاة على النبي في وقت محدد')),
            onTap: () async {
              final t = await showTimePicker(context: context, initialTime: TimeOfDay.now(), builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: false), child: w!));
              if (t == null || !context.mounted) return;
              await attempt(context, () async {
                final now = DateTime.now();
                var at1 = DateTime(now.year, now.month, now.day, t.hour, t.minute);
                if (!at1.isAfter(now)) at1 = at1.add(const Duration(days: 1));
                await initNotes();
                if (!await allowed()) return false;
                await at(600 + t.hour * 60 + t.minute, at1, 'صلِّ على النبي ﷺ', 'اللهم صل وسلم على نبينا محمد', 'salawat_voice', 'salawat', DateTimeComponents.time);
                return true;
              });
            },
          ),
          SwitchListTile(
            title: Text(tl('تذكيرات إيمانية بصوت العصفور')),
            value: prefs.getBool('tips') ?? false,
            onChanged: (v) async { await scheduleTips(v); if (mounted) setState(() {}); },
          ),
          ListTile(leading: const Icon(Icons.campaign, color: Color(0xFF25D366)), title: Text(tl('قناة رفيق مسلم على واتساب')), onTap: () => launchUrl(Uri.parse('https://whatsapp.com/channel/0029VbEmtHk002TGC3bnfi12'), mode: LaunchMode.externalApplication)),
          SwitchListTile(
            title: Text(tl('أذان الصلوات')),
            value: prefs.getBool('adhan') ?? false,
            onChanged: (v) async {
              await prefs.setBool('adhan', v);
              if (mounted) setState(() {});
              var ok = false;
              if (context.mounted) await attempt(context, () async => ok = await scheduleAdhan(v));
              if (v && !ok) await prefs.setBool('adhan', false);
              if (mounted) setState(() {});
            },
          ),
          SwitchListTile(
            title: Text(tl('تذكير الخميس والجمعة')),
            value: prefs.getBool('friday') ?? true,
            onChanged: (v) async {
              await prefs.setBool('friday', v);
              if (context.mounted) await attempt(context, () async { await scheduleFriday(); return true; });
              if (mounted) setState(() {});
            },
          ),
          SwitchListTile(
            title: Text(tr('تذكير الأذكار والضحى', 'Azkar and Duha reminders')),
            subtitle: Text(tl('يحتاج تحديد الموقع')),
            value: prefs.getBool('reminders') ?? true,
            onChanged: (v) async {
              await prefs.setBool('reminders', v);
              await scheduleReminders();
              if (mounted) setState(() {});
            },
          ),
          SwitchListTile(
            title: const Text('التاريخ الهجري على شاشة القفل'),
            subtitle: const Text('وللساعة والتاريخ على الرئيسية: اضغط مطولًا على الشاشة ← الأدوات ← رفيق مسلم'),
            value: prefs.getBool('hijri') ?? false,
            onChanged: (v) async {
              await prefs.setBool('hijri', v);
              await initNotes();
              await hijriNotice();
              if (mounted) setState(() {});
            },
          ),
          ListTile(
            leading: const Icon(Icons.stop_circle),
            title: Text(tl('إيقاف صوت الأذان أو الصلاة على النبي الآن')),
            onTap: () async {
              await initNotes();
              for (final n in await notes.getActiveNotifications()) {
                if (n.id != null) await notes.cancel(n.id!);
              }
              if (prefs.getBool('salawat') ?? false) await salawat(true);
            },
          ),
          Text(tr('شكل التطبيق', 'App style')),
          DropdownButton<int>(
            isExpanded: true,
            value: prefs.getInt('theme') ?? 0,
            items: [for (final (i, n) in const ['الحالي', 'الأخضر', 'القباب', 'الليلي', 'رمضان: الفانوس', 'رمضان: ليلة القدر', 'رمضان: الإفطار', 'رمضان: السحور'].indexed) DropdownMenuItem(value: i, child: Text(n))],
            onChanged: (v) async { await prefs.setInt('theme', v!); changed(); },
          ),
          Text(tl('المحافظة أو العاصمة (بدل تحديد الموقع)')),
          DropdownButton<String>(
            isExpanded: true,
            hint: Text(tl('اختر مكانك')),
            value: prefs.getString('gov'),
            items: [for (final g in governorates.keys) DropdownMenuItem(value: g, child: Text(g))],
            onChanged: (v) async {
              await prefs.setString('gov', v!);
              await prefs.setDouble('lat', governorates[v]!.$1);
              await prefs.setDouble('lng', governorates[v]!.$2);
              changed();
              await scheduleReminders();
              if (prefs.getBool('adhan') ?? false) await scheduleAdhan(true);
            },
          ),
          Text(tr('المظهر', 'Appearance')),
          DropdownButton<int>(
            isExpanded: true,
            value: prefs.getInt('mode') ?? 0,
            items: [
              DropdownMenuItem(value: 0, child: Text(tl('تلقائي: ليلي بعد المغرب'))),
              DropdownMenuItem(value: 1, child: Text(tl('نهاري'))),
              DropdownMenuItem(value: 2, child: Text(tl('ليلي'))),
            ],
            onChanged: (v) async { await prefs.setInt('mode', v!); changed(); },
          ),
          Text(tl('الخلفية (في الوضع النهاري)')),
          DropdownButton<int>(
            isExpanded: true,
            value: prefs.getInt('bg') ?? 0,
            items: [for (final e in backgrounds.entries) DropdownMenuItem(value: e.value, child: Text(e.key))],
            onChanged: (v) async { await prefs.setInt('bg', v!); changed(); },
          ),
          SwitchListTile(
            title: Text(tl('زخرفة إسلامية')),
            value: prefs.getBool('zk_on') ?? false,
            onChanged: (v) async { await prefs.setBool('zk_on', v); changed(); },
          ),
          Text(tl('لون الأيقونات')),
          Wrap(children: [
            for (final c in [0xFFC9A23F, 0xFF0B5D4B, 0xFF8E2C48, 0xFF2B5C9E, 0xFF7A4E2D])
              IconButton(icon: Icon(Icons.circle, color: Color(c)), onPressed: () async { await prefs.setInt('ic', c); changed(); })
          ]),
          Text(tl('عدد الأيقونات في الصف')),
          SegmentedButton<int>(
            segments: const [ButtonSegment(value: 2, label: Text('2')), ButtonSegment(value: 3, label: Text('3')), ButtonSegment(value: 4, label: Text('4'))],
            selected: {prefs.getInt('cols') ?? 3},
            onSelectionChanged: (v) async { await prefs.setInt('cols', v.first); changed(); },
          ),
          Text(tl('حجم الخط')),
          Slider(
            min: 0.8, max: 1.6, divisions: 4,
            value: prefs.getDouble('scale') ?? 1,
            onChanged: (v) async { await prefs.setDouble('scale', v); changed(); },
          ),
          ListTile(leading: const Icon(Icons.feedback), title: Text(t(10)), onTap: feedback),
          Text(tl('Language / لغة التطبيق')),
          DropdownButton<String>(
            isExpanded: true,
            value: prefs.getString('ui') ?? 'ar',
            items: [for (final e in ui.entries) DropdownMenuItem(value: e.key, child: Text(e.value[0]))],
            onChanged: (v) async { await prefs.setString('ui', v!); changed(); },
          ),
          Text(tl('ترجمة القرآن')),
          DropdownButton<String>(
            isExpanded: true,
            value: prefs.getString('lang') == 'tf' ? 'ar' : prefs.getString('lang') ?? 'ar',
            items: [for (final e in langs.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) async { await prefs.setString('lang', v!); changed(); },
          ),
          ExpansionTile(title: Text(tl('دليل الاستخدام')), children: [
            Text('القرآن: اختر السورة، ويُحفظ آخر موضع.\nالأذكار: اضغط العداد حتى ينتهي.\nالصلاة والقبلة: حدد موقعك أو مدينتك.\nالسبحة: اضغط الدائرة للعد.'),
          ]),
        ]),
      );
}

const governorates = <String, (double, double)>{
  'مكة المكرمة': (21.39, 39.86),
  'المدينة المنورة': (24.47, 39.61),
  'الرياض': (24.71, 46.68),
  'القدس': (31.78, 35.22),
  'عمّان': (31.95, 35.93),
  'دمشق': (33.51, 36.29),
  'بيروت': (33.89, 35.50),
  'بغداد': (33.31, 44.36),
  'الكويت': (29.38, 47.99),
  'الدوحة': (25.29, 51.53),
  'أبوظبي': (24.45, 54.38),
  'مسقط': (23.59, 58.41),
  'صنعاء': (15.37, 44.19),
  'الخرطوم': (15.50, 32.56),
  'طرابلس': (32.89, 13.19),
  'تونس': (36.81, 10.18),
  'الجزائر': (36.75, 3.06),
  'الرباط': (34.02, -6.84),
  'نواكشوط': (18.08, -15.98),
  'إسطنبول': (41.01, 28.98),
  'جاكرتا': (-6.21, 106.85),
  'كوالالمبور': (3.14, 101.69),
  'إسلام آباد': (33.68, 73.05),
  'القاهرة': (30.04, 31.24),
  'الجيزة': (30.01, 31.21),
  'الإسكندرية': (31.20, 29.92),
  'القليوبية': (30.46, 31.18),
  'الدقهلية': (31.04, 31.38),
  'الشرقية': (30.59, 31.50),
  'الغربية': (30.79, 31.00),
  'المنوفية': (30.55, 31.01),
  'البحيرة': (31.04, 30.47),
  'كفر الشيخ': (31.11, 30.94),
  'دمياط': (31.42, 31.81),
  'بورسعيد': (31.27, 32.30),
  'الإسماعيلية': (30.60, 32.27),
  'السويس': (29.97, 32.55),
  'الفيوم': (29.31, 30.84),
  'بني سويف': (29.07, 31.10),
  'المنيا': (28.09, 30.75),
  'أسيوط': (27.18, 31.18),
  'سوهاج': (26.56, 31.69),
  'قنا': (26.16, 32.73),
  'الأقصر': (25.69, 32.64),
  'أسوان': (24.09, 32.90),
  'البحر الأحمر': (27.26, 33.81),
  'الوادي الجديد': (25.45, 30.55),
  'مطروح': (31.35, 27.24),
  'شمال سيناء': (31.13, 33.80),
  'جنوب سيناء': (28.24, 33.62),
};
