import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'v14.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'azkar.dart';
import 'extra.dart';
import 'main.dart';

const _channel = AndroidNotificationDetails('azkar_rem', 'تذكير الأذكار',
    importance: Importance.high,
    priority: Priority.high,
    actions: [
      AndroidNotificationAction('open', 'فتح', showsUserInterface: true, cancelNotification: true),
      AndroidNotificationAction('later', 'بعد 15 دقيقة', showsUserInterface: true, cancelNotification: true),
      AndroidNotificationAction('skip', 'تجاهل', cancelNotification: true),
    ]);

Future<void> _plan(int id, DateTime time, String title, [String body = 'اضغط لقراءة الأذكار']) async {
  final exact = await notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.canScheduleExactNotifications() ?? false;
  await notes.zonedSchedule(id, title, body, tz.TZDateTime.from(time, tz.UTC),
      const NotificationDetails(android: _channel),
      payload: title,
      androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
}

/// الصباح بعد الفجر، الضحى بعد الشروق، المساء بعد العصر، النوم بعد العشاء بساعتين
Future<void> scheduleReminders() async {
  await initNotes();
  await hijriNotice();
  for (var i = 2000; i < 2056; i++) {
    await notes.cancel(i);
  }
  for (var i = 2200; i < 2260; i++) {
    await notes.cancel(i);
  }
  final lat = prefs.getDouble('lat'), lng = prefs.getDouble('lng');
  if (!(prefs.getBool('reminders') ?? true)) return;
  final start = DateTime.now();
  // ثلاثة تذكيرات ثابتة تتكرر يوميًا دون الحاجة لفتح التطبيق
  for (final (id, hour, title, body) in [
    (2220 + 19, 9, 'صلِّ على النبي ﷺ', 'اللهم صل وسلم على نبينا محمد'),
    (2220 + 18, 14, 'الحمد لله', 'الحمد لله حمدًا كثيرًا طيبًا مباركًا فيه'),
    (2220 + 17, 21, 'الاستغفار', 'أستغفر الله العظيم وأتوب إليه'),
  ]) {
    var at = DateTime(start.year, start.month, start.day, hour);
    if (!at.isAfter(start)) at = at.add(const Duration(days: 1));
    await notes.zonedSchedule(id, title, body, tz.TZDateTime.from(at, tz.UTC), const NotificationDetails(android: AndroidNotificationDetails('daily_zikr', 'تذكير يومي ثابت')),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
  }
  // تُعاد جدولتها مع كل فتح، فلا تظهر رسائل الغياب إلا لمن لم يفتح التطبيق
  for (final (slot, days, title, body) in [
    (2200, 2, 'ألا تريد الحسنات؟', 'وردك في انتظارك'),
    (2201, 3, 'ألا تريد الحسنات؟', 'دقائق مع القرآن والأذكار'),
    (2202, 5, 'شارك رفيق مسلم', 'الدال على الخير كفاعله'),
    (2203, 6, 'تابع قناة رفيق مسلم', 'قناتنا على واتساب'),
  ]) {
    await _plan(slot, start.add(Duration(days: days)), title, body);
  }
  if (lat == null || lng == null) return;
  final p = CalculationMethod.egyptian.getParameters()..madhab = Madhab.shafi;
  final now = DateTime.now();
  var id = 2000;
  for (var d = 0; d < 14; d++) {
    final t = PrayerTimes(Coordinates(lat, lng), DateComponents.from(now.add(Duration(days: d))), p);
    for (final (title, time) in [
      ('أذكار الصباح', t.fajr.add(const Duration(minutes: 20))),
      ('صلاة الضحى', t.sunrise.add(const Duration(minutes: 20))),
      ('أذكار المساء', t.asr.add(const Duration(minutes: 20))),
      ('أذكار النوم', t.isha.add(const Duration(hours: 2))),
    ]) {
      final slot = id++;
      if (time.isAfter(now)) await _plan(slot, time, title);
    }
    final day = now.add(Duration(days: d));
    final next = day.add(const Duration(days: 1));
    final white = [13, 14, 15].contains(HijriCalendar.fromDate(next).hDay);
    final weekly = next.weekday == DateTime.monday || next.weekday == DateTime.thursday;
    final eve = t.asr.add(const Duration(hours: 1));
    if ((white || weekly) && eve.isAfter(now)) {
      await _plan(2210 + d, eve, white ? 'غدًا من الأيام البيض' : 'غدًا صيام سنة', 'لا تنس نية الصيام والسحور');
    }
    if (d < 7) {
      final fajr = PrayerTimes(Coordinates(lat, lng), DateComponents.from(next), p).fajr;
      final third = fajr.subtract(fajr.difference(t.maghrib) ~/ 3);
      if (third.isAfter(now)) await _plan(2230 + d, third, 'الثلث الأخير من الليل', 'وقت الدعاء والاستغفار');
    }
  }
}

/// التاريخ الهجري كإشعار ثابت يظهر على شاشة القفل
Future<void> hijriNotice() async {
  for (var i = 2300; i < 2331; i++) {
    await notes.cancel(i);
  }
  if (!(prefs.getBool('hijri') ?? false)) return;
  const months = ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'];
  const details = NotificationDetails(android: AndroidNotificationDetails('hijri_lock', 'التاريخ الهجري',
      importance: Importance.defaultImportance, playSound: false, enableVibration: false, onlyAlertOnce: true, ongoing: true, showWhen: false, visibility: NotificationVisibility.public, timeoutAfter: 86400000));
  String words(DateTime d) {
    final h = HijriCalendar.fromDate(d);
    return '${h.hDay} ${months[h.hMonth - 1]} ${h.hYear} هـ';
  }
  final now = DateTime.now();
  await notes.show(2300, words(now), 'رفيق مسلم', details);
  for (var i = 1; i <= 30; i++) {
    await notes.zonedSchedule(2300 + i, words(now.add(Duration(days: i))), 'رفيق مسلم', tz.TZDateTime.from(DateTime(now.year, now.month, now.day + i, 0, 1), tz.UTC), details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
  }
}

Future<void> onReminder(NotificationResponse r) async {
  final title = r.payload;
  if (title == null || r.actionId == 'skip') return;
  if (r.actionId == 'later') {
    await _plan(2100, DateTime.now().add(const Duration(minutes: 15)), title);
  } else if (title.startsWith('تابع')) {
    await launchUrl(Uri.parse('https://whatsapp.com/channel/0029VbEmtHk002TGC3bnfi12'), mode: LaunchMode.externalApplication);
  } else if (title.startsWith('شارك')) {
    await launchUrl(Uri.https('wa.me', '/', {'text': 'جرّب تطبيق رفيق مسلم\n$appLink'}), mode: LaunchMode.externalApplication);
  } else if (title.startsWith('أذكار')) {
    navKey.currentState?.push(MaterialPageRoute(builder: (_) => const AzkarList()));
  }
}
