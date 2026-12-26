import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'extra.dart';
import 'main.dart';

// اجعلها true بعد إضافة sounds/adhan1.mp3 إلى adhan5.mp3
const hasVoices = true;
// كل صلاة لها صوت: غيّر الأرقام لتبديل الأصوات
const voices = {'الفجر': 1, 'الظهر': 2, 'العصر': 3, 'المغرب': 4, 'العشاء': 5};

Future<bool> scheduleAdhan(bool on) async {
  await initNotes();
  for (var i = 100; i < 135; i++) {
    await notes.cancel(i);
  }
  if (on) {
    final lat = prefs.getDouble('lat'), lng = prefs.getDouble('lng');
    if (lat == null || lng == null || !await allowed()) return false;
    final p = CalculationMethod.egyptian.getParameters()..madhab = Madhab.shafi;
    final now = DateTime.now();
    var id = 100;
    for (var d = 0; d < 7; d++) {
      final t = PrayerTimes(Coordinates(lat, lng), DateComponents.from(now.add(Duration(days: d))), p);
      for (final (name, time) in [('الفجر', t.fajr), ('الظهر', t.dhuhr), ('العصر', t.asr), ('المغرب', t.maghrib), ('العشاء', t.isha)]) {
        final slot = id++;
        if (!time.isAfter(now)) continue;
        final n = voices[name]!;
        await notes.zonedSchedule(
          slot, 'حان الآن وقت صلاة $name', 'حي على الصلاة',
          tz.TZDateTime.from(time, tz.UTC),
          NotificationDetails(
              android: AndroidNotificationDetails(hasVoices ? 'adhan_voice$n' : 'prayer$n', 'أذان $name',
                  importance: Importance.max,
                  priority: Priority.max,
                  sound: hasVoices ? RawResourceAndroidNotificationSound('adhan$n') : null,
                  audioAttributesUsage: AudioAttributesUsage.alarm)),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }
  await prefs.setBool('adhan', on);
  return true;
}
