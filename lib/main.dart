import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'quran.dart';
import 'azkar.dart';
import 'prayer.dart';
import 'tasbih.dart';

late SharedPreferences prefs;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  runApp(const App());
}

void open(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

class App extends StatelessWidget {
  const App({super.key});
  ThemeData theme(Brightness b) => ThemeData(
      colorSchemeSeed: const Color(0xFF0B5D4B), brightness: b);
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'رفيق المسلم',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        home: const Home(),
      );
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    final items = <(String, IconData, Widget)>[
      ('القرآن الكريم', Icons.menu_book, const SurahList()),
      ('الأذكار', Icons.auto_awesome, const AzkarList()),
      ('مواقيت الصلاة', Icons.schedule, const PrayerPage()),
      ('السبحة', Icons.touch_app, const TasbihPage()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('رفيق المسلم')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('السلام عليكم ورحمة الله وبركاته',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        for (final (title, icon, page) in items)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Icon(icon, color: const Color(0xFFC9A23F)),
              title: Text(title),
              onTap: () => open(context, page),
            ),
          ),
      ]),
    );
  }
}
