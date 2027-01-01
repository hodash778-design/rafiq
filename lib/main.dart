import 'lang.dart';
import 'wallpapers.dart';
import 'searchable.dart';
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
import 'pro.dart';
import 'plus.dart';
import 'tajweed.dart';
import 'design.dart';
import 'prophets.dart';
import 'extra2.dart';
import 'v14.dart';
import 'update.dart';
import 'practice.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'adhan_alerts.dart';
import 'dart:async';
import 'reminders.dart';
import 'push.dart';
import 'games.dart';
import 'guide.dart';
import 'ramadan.dart';
import 'companions.dart';
import 'fun.dart';
import 'hsearch.dart';
import 'package:adhan/adhan.dart';

late SharedPreferences prefs;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  try {
    await JustAudioBackground.init(androidNotificationChannelId: 'quran_player', androidNotificationChannelName: 'القرآن', androidNotificationOngoing: true);
  } catch (e) {
    debugPrint('$e');
  }
  runApp(const App());
  var last = themeNow();
  Timer.periodic(const Duration(minutes: 1), (_) {
    if (themeNow() != last) {
      last = themeNow();
      refresh.value++;
    }
  });
  try {
    await initNotes();
    await allowed();
    if (prefs.getBool('adhan') ?? false) await scheduleAdhan(true);
    if (prefs.getBool('salawat') ?? false) await salawat(true);
    await scheduleFriday();
    await scheduleReminders();
    initPush();
    final launch = await notes.getNotificationAppLaunchDetails();
    if ((launch?.didNotificationLaunchApp ?? false) && launch?.notificationResponse != null) {
      await onReminder(launch!.notificationResponse!);
    }
    if (prefs.getBool('tips') ?? false) await scheduleTips(true);
  } catch (e) {
    debugPrint('$e');
  }
}

void open(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

final refresh = ValueNotifier(0);
final navKey = GlobalKey<NavigatorState>();

String? artOf(Widget p) => switch (p) {
      Mushaf() || SurahList() => 'quran',
      PrayerPage() => 'mosque',
      Calendar() => 'crescent',
      AzkarList() => 'lantern',
      Sebha() => 'beads',
      HadithPage() => 'books',
      Ahkam() => 'scale',
      Radios() || Reciters() => 'mic',
      _ => null,
    };

// الوضع التلقائي: ليلي من المغرب حتى الفجر
ThemeMode themeNow() {
  final mode = prefs.getInt('mode') ?? 0;
  final lat = prefs.getDouble('lat'), lng = prefs.getDouble('lng');
  if (mode != 0 || lat == null || lng == null) return ThemeMode.values[mode];
  final now = DateTime.now();
  final t = PrayerTimes(Coordinates(lat, lng), DateComponents.from(now), CalculationMethod.egyptian.getParameters());
  return now.isBefore(t.fajr) || now.isAfter(t.maghrib) ? ThemeMode.dark : ThemeMode.light;
}
const backgrounds = {'افتراضي': 0, 'كريمي': 0xFFF6F0DC, 'أخضر هادئ': 0xFFE3F0EA, 'أزرق هادئ': 0xFFE6EEF6};

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: refresh,
        builder: (_, __, ___) => MaterialApp(
          title: 'رفيق المسلم',
          debugShowCheckedModeBanner: false,
          locale: Locale(prefs.getString('ui') ?? 'ar'),
          supportedLocales: [for (final l in ui.keys) Locale(l)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme(Brightness.light),
          darkTheme: appTheme(Brightness.dark),
          themeMode: themeNow(),
          navigatorKey: navKey,
          builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c).copyWith(
                  textScaler: TextScaler.linear(prefs.getDouble('scale') ?? 1)),
              child: Fx(child!)),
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
          final next = list.map((e) => (e.$1, adjusted(e.$1, e.$2))).firstWhere((e) => e.$2.isAfter(now));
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
  Widget build(BuildContext context) => ValueListenableBuilder(valueListenable: refresh, builder: (context, _, __) => content(context));

  Widget content(BuildContext context) {
    final items = <(String, IconData, Widget)>[
      ('رفيق', Icons.support_agent, const Rafiq()),
      ('الصحابة', Icons.groups, const Companions()),
      ('المساجد', Icons.mosque, const Mosques()),
      ('بحث الأحاديث', Icons.manage_search, const HadithSearch()),
      ('الألعاب', Icons.sports_esports, const Games()),
      ('دليل الصلاة', Icons.menu_book, const Guide()),
      ('رمضان كريم', Icons.nights_stay, const Ramadan()),
      ('صورتي', Icons.face, const Avatars()),
      ('قصص الأنبياء', Icons.child_care, const Prophets()),
      ('الحفظ', Icons.school, const Hifz()),
      ('السيرة', Icons.history_edu, const History()),
      ('الاستوديو', Icons.brush, const Studio()),
      ('خلفيات إسلامية', Icons.wallpaper, const Wallpapers()),
      ('الأطفال', Icons.child_friendly, const Kids()),
      ('التجويد', Icons.palette, const Tajweed()),
      ('الأدعية', Icons.volunteer_activism, const Duas()),
      ('الأحكام', Icons.balance, const Ahkam()),
      ('أورادي', Icons.flag, const Wirds()),
      ('الإذاعة', Icons.radio, const Radios()),
      ('التفسير', Icons.menu_book, const Tafsir()),
      ('المصادر', Icons.info, const Sources()),
      ('المصحف', Icons.auto_stories, const Mushaf()),
      ('أذكار بعد الصلاة', Icons.done_all, const AfterPrayer()),
      ('المفضلة', Icons.favorite, const Favorites()),
      (t(1), Icons.menu_book, const SurahList()),
      (t(2), Icons.auto_awesome, const AzkarList()),
      (t(3), Icons.explore, const PrayerPage()),
      (t(4), Icons.touch_app, const Sebha()),
      (t(5), Icons.library_books, const HadithPage()),
      (t(6), Icons.star, const NamesPage()),
      (t(7), Icons.calendar_month, const Calendar()),
      (t(8), Icons.headphones, const Reciters()),
      (t(9), Icons.search, const SearchPage()),
    ];
    return Scaffold(
      appBar: AppBar(
          title: Text(tl('رفيق مسلم')),
          leading: IconButton(icon: myAvatar() ?? const Icon(Icons.account_circle, size: 30), onPressed: () => open(context, const Login())),
          actions: [Builder(builder: (c) => IconButton(icon: const Icon(Icons.settings), onPressed: () => Scaffold.of(c).openEndDrawer()))]),
      endDrawer: const SideMenu(),
      bottomNavigationBar: NavigationBar(
          onDestinationSelected: (i) {
            if (i > 0) open(context, [const Mushaf(), const AzkarList(), const Forum(), const PrayerPage()][i - 1]);
          },
          destinations: [
            const NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
            const NavigationDestination(icon: Icon(Icons.auto_stories), label: 'المصحف'),
            NavigationDestination(icon: const Icon(Icons.auto_awesome), label: t(2)),
            const NavigationDestination(icon: Icon(Icons.forum), label: 'المنتدى'),
            const NavigationDestination(icon: Icon(Icons.mosque), label: 'الصلاة'),
          ]),
      body: Stack(children: [if ((prefs.getInt('theme') ?? 0) >= 4) Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: RamadanBg(prefs.getInt('theme')! - 4)))), CustomPaint(
          painter: (prefs.getBool('zk_on') ?? false) ? Zakhrafa() : null,
          child: ListView(padding: EdgeInsets.fromLTRB(12, ramadanOn ? 70 : 12, 12, 12), children: [
        const UpdateCheck(),
        const Header(),
        const SizedBox(height: 8),
        const NextPrayer(),
        const DailyVerse(),
        Card(
            child: ListTile(
                leading: const Icon(Icons.volunteer_activism),
                title: Text(tl('التطبيق صدقة جارية، شاركه لتنال أجر الدلالة على الخير')),
                onTap: () => launchUrl(Uri.https('wa.me', '/', {'text': 'جرّب تطبيق رفيق مسلم: قرآن وأذكار ومواقيت. انشره صدقة جارية.\n$appLink'}), mode: LaunchMode.externalApplication))),
        if (((prefs.getInt('theme') ?? 0) == 0 && Theme.of(context).brightness == Brightness.light) || prefs.getInt('theme') == 4 || prefs.getInt('theme') == 6)
        GridView.count(
          crossAxisCount: prefs.getInt('cols') ?? 3,
          childAspectRatio: (prefs.getInt('cols') ?? 3) == 4 ? .7 : .9,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (title, icon, page) in [...items]..sort((a, b) => rank(a.$3).compareTo(rank(b.$3))))
              Tile(art: artOf(page), (prefs.getString('ui') ?? 'ar') == 'ar' ? title : english[title] ?? title, icon, () => open(context, page), 100 / (prefs.getInt('cols') ?? 3), Color(prefs.getInt('ic') ?? 0xFFD4AF5A)),
          ],
        )
        else
          themedHome(prefs.getInt('theme') ?? 0, Theme.of(context).brightness == Brightness.dark || prefs.getInt('theme') == 3, [
            for (final (title, icon, page) in [...items]..sort((a, b) => rank(a.$3).compareTo(rank(b.$3))))
              ((prefs.getString('ui') ?? 'ar') == 'ar' ? title : english[title] ?? title, icon, artOf(page), () => open(context, page)),
          ]),
      ])), if (ramadanOn) const Positioned(top: 0, left: 0, right: 0, child: Garland())]),
    );
  }
}

class Tafsir extends StatelessWidget {
  const Tafsir({super.key});
  @override
  Widget build(BuildContext context) => page(
      'التفسير الميسر',
      loaded('quran', (q) => Searchable((match) {
          final shown = [for (var n = 0; n < q.length; n++) if (match('${q[n]['name']}')) n];
          return ListView.builder(
          itemCount: shown.length,
          itemBuilder: (_, n) {
            final i = shown[n];
            return ListTile(
              title: Text('سورة ${q[i]['name']}'),
              onTap: () => open(context, page('تفسير سورة ${q[i]['name']}', loaded('quran_tf', (tf) => ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: (q[i]['verses'] as List).length,
                  itemBuilder: (_, v) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
                        Text('${q[i]['verses'][v]['text']} ﴿${v + 1}﴾', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 23, height: 2.1)),
                        SelectableText('${tf[i]['verses'][v]['translation']}', style: const TextStyle(height: 1.9)),
                      ]))))))));
          });
        })));
}

const english = {'رمضان كريم': 'Ramadan', 'دليل الصلاة': 'Prayer Guide', 'الألعاب': 'Games', 'الصحابة': 'Companions', 'المساجد': 'Mosques', 'المسابقة': 'Quiz', 'صورتي': 'My Photo', 'بحث الأحاديث': 'Hadith Search', 'المصادر': 'Sources', 'المصحف': 'Mushaf', 'أذكار بعد الصلاة': 'After Prayer', 'المفضلة': 'Favorites', 'الأحكام': 'Rulings', 'أورادي': 'My Wird', 'الأدعية': 'Duas', 'رفيق': 'رفيق', 'حسابي': 'Account', 'التجويد': 'Tajweed', 'قصص الأنبياء': 'Prophets', 'الحفظ': 'Memorize', 'السيرة': 'Seerah', 'الاستوديو': 'Studio', 'الأطفال': 'Kids', 'المنتدى': 'Forum', 'الإذاعة': 'Radio', 'التفسير': 'Tafsir'};

// الأهم في الأعلى
int rank(Widget w) {
  if (w is Ramadan) return -1;
  const order = [SurahList, Mushaf, AzkarList, Reciters, PrayerPage, HadithPage, Ahkam, Radios, NamesPage, Tafsir, AfterPrayer, Sebha, Wirds, Duas];
  final i = order.indexOf(w.runtimeType);
  return i < 0 ? order.length : i;
}
