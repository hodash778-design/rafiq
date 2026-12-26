import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'quran.dart';
import 'azkar.dart';
import 'prayer.dart';
import 'tasbih.dart';
import 'extra.dart';
import 'more.dart';
import 'library.dart';
import 'adhan_alerts.dart';
import 'package:adhan/adhan.dart';

late SharedPreferences prefs;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  runApp(const App());
  if (prefs.getBool('adhan') ?? false) scheduleAdhan(true);
}

void open(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

final refresh = ValueNotifier(0);
const backgrounds = {'افتراضي': 0, 'كريمي': 0xFFF6F0DC, 'أخضر هادئ': 0xFFE3F0EA, 'أزرق هادئ': 0xFFE6EEF6};

class App extends StatelessWidget {
  const App({super.key});
  ThemeData theme(Brightness b) {
    final bg = prefs.getInt('bg') ?? 0;
    return ThemeData(
        colorSchemeSeed: const Color(0xFF0B5D4B),
        brightness: b,
        scaffoldBackgroundColor: b == Brightness.light && bg != 0 ? Color(bg) : null);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: refresh,
        builder: (_, __, ___) => MaterialApp(
          title: 'رفيق المسلم',
          debugShowCheckedModeBanner: false,
          locale: Locale(prefs.getString('ui') ?? 'ar'),
          supportedLocales: [for (final l in ui.keys) Locale(l)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: theme(Brightness.light),
          darkTheme: theme(Brightness.dark),
          themeMode: ThemeMode.values[prefs.getInt('mode') ?? 0],
          builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c).copyWith(
                  textScaler: TextScaler.linear(prefs.getDouble('scale') ?? 1)),
              child: child!),
          home: const Home(),
        ),
      );
}

class NextPrayer extends StatelessWidget {
  const NextPrayer({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 20)),
      builder: (context, _) {
        final lat = prefs.getDouble('lat'), lng = prefs.getDouble('lng');
        var title = 'حدد موقعك لعرض الصلاة القادمة', sub = 'اضغط هنا';
        if (lat != null && lng != null) {
          final now = DateTime.now();
          final p = CalculationMethod.egyptian.getParameters()..madhab = Madhab.shafi;
          final list = <(String, DateTime)>[];
          for (var d = 0; d < 2; d++) {
            final t = PrayerTimes(Coordinates(lat, lng),
                DateComponents.from(now.add(Duration(days: d))), p);
            list.addAll([('الفجر', t.fajr), ('الظهر', t.dhuhr), ('العصر', t.asr), ('المغرب', t.maghrib), ('العشاء', t.isha)]);
          }
          final next = list.firstWhere((e) => e.$2.isAfter(now));
          final left = next.$2.difference(now);
          title = '${next.$1}  ${TimeOfDay.fromDateTime(next.$2.toLocal()).format(context)}';
          sub = 'متبقي ${left.inHours} ساعة و${left.inMinutes % 60} دقيقة';
        }
        return Card(
          color: const Color(0xFF0B5D4B),
          child: ListTile(
            contentPadding: const EdgeInsets.all(20),
            title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 24)),
            subtitle: Text(sub, style: const TextStyle(color: Color(0xFFE8CF8A))),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const PrayerPage()));
              refresh.value++;
            },
          ),
        );
      });
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    final items = <(String, IconData, Widget)>[
      ('المصحف', Icons.auto_stories, const Mushaf()),
      ('أذكار بعد الصلاة', Icons.done_all, const AfterPrayer()),
      ('المفضلة', Icons.favorite, const Favorites()),
      (t(1), Icons.menu_book, const SurahList()),
      (t(2), Icons.auto_awesome, const AzkarList()),
      (t(3), Icons.explore, const PrayerPage()),
      (t(4), Icons.touch_app, const TasbihPage()),
      (t(5), Icons.library_books, const HadithPage()),
      (t(6), Icons.star, const NamesPage()),
      (t(7), Icons.calendar_month, const CalendarPage()),
      (t(8), Icons.headphones, const ListenPage()),
      (t(9), Icons.search, const SearchPage()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('رفيق المسلم')),
      endDrawer: const SideMenu(),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('السلام عليكم ورحمة الله وبركاته', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 12),
        const NextPrayer(),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (title, icon, page) in items)
              Card(
                child: InkWell(
                  onTap: () => open(context, page),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(icon, size: 48, color: const Color(0xFFC9A23F)),
                    Text(title),
                  ]),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}
