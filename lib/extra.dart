import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
import 'more.dart';
import 'pro.dart';
import 'v14.dart';
import 'adhan_alerts.dart';

final notes = FlutterLocalNotificationsPlugin();

Future<void> initNotes() => notes.initialize(const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher')));

Future<bool> allowed() async =>
    await notes
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission() !=
    false;

Future<bool> salawat(bool on) async {
  await initNotes();
  await notes.cancel(1);
  await clear(200, 80);
  if (on) {
    if (!await allowed()) return false;
    final every = prefs.getInt('every') ?? 60, now = DateTime.now();
    var time = now.add(Duration(minutes: every));
    if (every == 0) {
      final m = prefs.getInt('salawatAt') ?? 600;
      time = DateTime(now.year, now.month, now.day, m ~/ 60, m % 60);
      if (!time.isAfter(now)) time = time.add(const Duration(days: 1));
    }
    for (var i = 0; i < (every == 0 ? 1 : 1440 ~/ every); i++) {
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
                labelText: 'ابحث في جوجل',
                suffixIcon: IconButton(icon: ShaderMask(shaderCallback: (r) => const SweepGradient(colors: [Colors.blue, Colors.green, Colors.amber, Colors.red, Colors.blue]).createShader(r), child: const Icon(Icons.travel_explore, color: Colors.white, size: 30)), onPressed: () => google(search.text))),
          ),
          SwitchListTile(
            title: const Text('تذكير الصلاة على النبي ﷺ'),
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
            title: const Text('منبه صلاة على النبي في وقت محدد'),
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
            title: const Text('تذكيرات إيمانية بصوت العصفور'),
            value: prefs.getBool('tips') ?? false,
            onChanged: (v) async { await scheduleTips(v); if (mounted) setState(() {}); },
          ),
          ListTile(leading: const Icon(Icons.campaign, color: Color(0xFF25D366)), title: const Text('قناة رفيق مسلم على واتساب'), onTap: () => launchUrl(Uri.parse('https://whatsapp.com/channel/0029VbEmtHk002TGC3bnfi12'), mode: LaunchMode.externalApplication)),
          SwitchListTile(
            title: const Text('أذان الصلوات'),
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
            title: const Text('تذكير الخميس والجمعة'),
            value: prefs.getBool('friday') ?? true,
            onChanged: (v) async {
              await prefs.setBool('friday', v);
              if (context.mounted) await attempt(context, () async { await scheduleFriday(); return true; });
              if (mounted) setState(() {});
            },
          ),
          const Text('المظهر'),
          DropdownButton<int>(
            isExpanded: true,
            value: prefs.getInt('mode') ?? 0,
            items: const [
              DropdownMenuItem(value: 0, child: Text('حسب الجهاز')),
              DropdownMenuItem(value: 1, child: Text('نهاري')),
              DropdownMenuItem(value: 2, child: Text('ليلي')),
            ],
            onChanged: (v) async { await prefs.setInt('mode', v!); changed(); },
          ),
          const Text('الخلفية (في الوضع النهاري)'),
          DropdownButton<int>(
            isExpanded: true,
            value: prefs.getInt('bg') ?? 0,
            items: [for (final e in backgrounds.entries) DropdownMenuItem(value: e.value, child: Text(e.key))],
            onChanged: (v) async { await prefs.setInt('bg', v!); changed(); },
          ),
          SwitchListTile(
            title: const Text('زخرفة إسلامية'),
            value: prefs.getBool('zk_on') ?? false,
            onChanged: (v) async { await prefs.setBool('zk_on', v); changed(); },
          ),
          const Text('لون الأيقونات'),
          Wrap(children: [
            for (final c in [0xFFC9A23F, 0xFF0B5D4B, 0xFF8E2C48, 0xFF2B5C9E, 0xFF7A4E2D])
              IconButton(icon: Icon(Icons.circle, color: Color(c)), onPressed: () async { await prefs.setInt('ic', c); changed(); })
          ]),
          const Text('عدد الأيقونات في الصف'),
          SegmentedButton<int>(
            segments: const [ButtonSegment(value: 2, label: Text('2')), ButtonSegment(value: 3, label: Text('3')), ButtonSegment(value: 4, label: Text('4'))],
            selected: {prefs.getInt('cols') ?? 3},
            onSelectionChanged: (v) async { await prefs.setInt('cols', v.first); changed(); },
          ),
          const Text('حجم الخط'),
          Slider(
            min: 0.8, max: 1.6, divisions: 4,
            value: prefs.getDouble('scale') ?? 1,
            onChanged: (v) async { await prefs.setDouble('scale', v); changed(); },
          ),
          ListTile(leading: const Icon(Icons.feedback), title: Text(t(10)), onTap: feedback),
          const Text('Language / لغة التطبيق'),
          DropdownButton<String>(
            isExpanded: true,
            value: prefs.getString('ui') ?? 'ar',
            items: [for (final e in ui.entries) DropdownMenuItem(value: e.key, child: Text(e.value[0]))],
            onChanged: (v) async { await prefs.setString('ui', v!); changed(); },
          ),
          const Text('ترجمة القرآن'),
          DropdownButton<String>(
            isExpanded: true,
            value: prefs.getString('lang') == 'tf' ? 'ar' : prefs.getString('lang') ?? 'ar',
            items: [for (final e in langs.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) async { await prefs.setString('lang', v!); changed(); },
          ),
          const ExpansionTile(title: Text('دليل الاستخدام'), children: [
            Text('القرآن: اختر السورة، ويُحفظ آخر موضع.\nالأذكار: اضغط العداد حتى ينتهي.\nالصلاة والقبلة: حدد موقعك أو مدينتك.\nالسبحة: اضغط الدائرة للعد.'),
          ]),
        ]),
      );
}
