import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
import 'more.dart';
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
  if (on) {
    if (!await allowed()) return false;
    await notes.periodicallyShow(
      1, 'صلِّ على النبي ﷺ', 'اللهم صل وسلم على نبينا محمد', RepeatInterval.hourly,
      const NotificationDetails(android: AndroidNotificationDetails('salawat_voice', 'الصلاة على النبي',
          sound: RawResourceAndroidNotificationSound('salawat'),
          importance: Importance.high, priority: Priority.high)),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
  await prefs.setBool('salawat', on);
  return true;
}

class SideMenu extends StatefulWidget {
  const SideMenu({super.key});
  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu> {
  static const langs = {
    'ar': 'بدون', 'tf': 'التفسير الميسر', 'en': 'English', 'fr': 'Français', 'es': 'Español',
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
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: () => google(search.text))),
          ),
          SwitchListTile(
            title: const Text('تذكير الصلاة على النبي ﷺ'),
            subtitle: const Text('كل ساعة تقريبًا'),
            value: prefs.getBool('salawat') ?? false,
            onChanged: (v) async {
              await salawat(v);
              if (mounted) setState(() {});
            },
          ),
          SwitchListTile(
            title: const Text('أذان الصلوات'),
            subtitle: const Text('حدد موقعك أولًا، وافتح التطبيق مرة كل أسبوع'),
            value: prefs.getBool('adhan') ?? false,
            onChanged: (v) async {
              final ok = await scheduleAdhan(v);
              if (!context.mounted) return;
              if (!ok) {
                showDialog(context: context, builder: (_) => const AlertDialog(content: Text('حدد موقعك من صفحة الصلاة واسمح بالإشعارات.')));
              }
              setState(() {});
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
          const Text('التفسير أو ترجمة القرآن'),
          DropdownButton<String>(
            isExpanded: true,
            value: prefs.getString('lang') ?? 'ar',
            items: [for (final e in langs.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) async { await prefs.setString('lang', v!); changed(); },
          ),
          const ExpansionTile(title: Text('دليل الاستخدام'), children: [
            Text('القرآن: اختر السورة، ويُحفظ آخر موضع.\nالأذكار: اضغط العداد حتى ينتهي.\nالصلاة والقبلة: حدد موقعك أو مدينتك.\nالسبحة: اضغط الدائرة للعد.'),
          ]),
        ]),
      );
}
