import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'extra.dart';
import 'main.dart';

const voices = {'الفجر': 1, 'الظهر': 2, 'العصر': 3, 'المغرب': 4, 'العشاء': 5};

Future<void> at(int id, DateTime time, String title, String body, String channel, String? sound, [DateTimeComponents? repeat]) async {
  final exact = await notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.canScheduleExactNotifications() ?? false;
  await notes.zonedSchedule(
    id, title, body, tz.TZDateTime.from(time, tz.UTC),
    NotificationDetails(
        android: AndroidNotificationDetails(channel, channel,
            importance: Importance.max,
            priority: Priority.max,
            sound: sound == null ? null : RawResourceAndroidNotificationSound(sound),
            actions: const [AndroidNotificationAction('stop', 'إيقاف', cancelNotification: true)])),
    androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
    matchDateTimeComponents: repeat,
    uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
  );
}

Future<void> clear(int from, int count) async {
  for (var i = from; i < from + count; i++) {
    await notes.cancel(i);
  }
}

Future<bool> scheduleAdhan(bool on) async {
  await initNotes();
  await clear(100, 35);
  // 90 يومًا مقدمًا، ولا تعاد الجدولة إلا بعد أسبوع أو تغيير الموقع
  final mark = '${prefs.getDouble('lat')},${prefs.getDouble('lng')}';
  final last = prefs.getInt('adhanDone') ?? 0;
  if (on && prefs.getString('adhanAt') == mark && DateTime.now().millisecondsSinceEpoch - last < 7 * 86400000) return true;
  await prefs.remove('adhanAt');
  await clear(1000, 450);
  if (on) {
    final lat = prefs.getDouble('lat'), lng = prefs.getDouble('lng');
    if (lat == null || lng == null || !await allowed()) return false;
    final p = CalculationMethod.egyptian.getParameters()..madhab = Madhab.shafi;
    final now = DateTime.now();
    var id = 1000;
    for (var d = 0; d < 90; d++) {
      final t = PrayerTimes(Coordinates(lat, lng), DateComponents.from(now.add(Duration(days: d))), p);
      for (final (name, time) in [('الفجر', t.fajr), ('الظهر', t.dhuhr), ('العصر', t.asr), ('المغرب', t.maghrib), ('العشاء', t.isha)]) {
        final slot = id++;
        final n = voices[name]!;
        final due = adjusted(name, time);
        if (due.isAfter(now)) await at(slot, due, 'حان وقت صلاة $name', 'حي على الصلاة', 'azan$n', 'adhan$n');
      }
    }
  }
  await prefs.setBool('adhan', on);
  if (on) {
    await prefs.setString('adhanAt', mark);
    await prefs.setInt('adhanDone', DateTime.now().millisecondsSinceEpoch);
  }
  return true;
}

// الخميس والجمعة: الكهف والصلاة على النبي
Future<void> scheduleFriday() async {
  await initNotes();
  await clear(300, 8);
  if (!(prefs.getBool('friday') ?? true)) return;
  final now = DateTime.now();
  for (final (id, weekday, hour) in [(300, DateTime.thursday, 20), (301, DateTime.friday, 9)]) {
    var time = DateTime(now.year, now.month, now.day, hour);
    while (time.weekday != weekday || !time.isAfter(now)) {
      time = DateTime(time.year, time.month, time.day + 1, hour);
    }
    await at(id, time, 'سورة الكهف والصلاة على النبي ﷺ', 'أكثروا من الصلاة على النبي ليلة الجمعة ويومها', 'friday', null, DateTimeComponents.dayOfWeekAndTime);
  }
}

DateTime adjusted(String name, DateTime t) => t.add(Duration(minutes: prefs.getInt('adj_$name') ?? 0));

Future<void> testAdhan(String name) async {
  await initNotes();
  await allowed();
  final n = voices[name]!;
  await notes.show(900 + n, 'تجربة أذان $name', 'اسحب الإشعار للإيقاف',
      NotificationDetails(android: AndroidNotificationDetails('azan$n', 'azan$n', importance: Importance.max, priority: Priority.max, sound: RawResourceAndroidNotificationSound('adhan$n'))));
}
