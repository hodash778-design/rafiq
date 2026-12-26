import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'main.dart';
import 'compass.dart';

class PrayerPage extends StatefulWidget {
  const PrayerPage({super.key});
  @override
  State<PrayerPage> createState() => _PrayerState();
}

class _PrayerState extends State<PrayerPage> {
  static const cities = {
    'القاهرة': (30.044, 31.236),
    'الإسكندرية': (31.2, 29.919),
    'المنصورة': (31.041, 31.379),
    'أسيوط': (27.181, 31.184),
    'أسوان': (24.089, 32.9),
  };
  String message = '';

  Future<void> setPlace(double lat, double lng) async {
    await prefs.setDouble('lat', lat);
    await prefs.setDouble('lng', lng);
    if (mounted) setState(() => message = '');
  }

  Future<void> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw 'off';
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) throw 'denied';
      final pos = await Geolocator.getCurrentPosition();
      await setPlace(pos.latitude, pos.longitude);
    } catch (_) {
      if (mounted) setState(() => message = 'تعذر تحديد الموقع، اختر مدينتك.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lat = prefs.getDouble('lat'), lng = prefs.getDouble('lng');
    final rows = <Widget>[
      const Text('نستخدم موقعك لحساب المواقيت والقبلة على جهازك فقط.'),
      FilledButton(onPressed: locate, child: const Text('تحديد موقعي')),
      DropdownButton<String>(
        hint: const Text('أو اختر مدينة'),
        items: [for (final c in cities.keys) DropdownMenuItem(value: c, child: Text(c))],
        onChanged: (c) => setPlace(cities[c]!.$1, cities[c]!.$2),
      ),
      if (message.isNotEmpty) Text(message),
    ];
    if (lat != null && lng != null) {
      final place = Coordinates(lat, lng);
      final params = CalculationMethod.egyptian.getParameters()..madhab = Madhab.shafi;
      final t = PrayerTimes.today(place, params);
      final times = {
        'الفجر': t.fajr, 'الشروق': t.sunrise, 'الظهر': t.dhuhr,
        'العصر': t.asr, 'المغرب': t.maghrib, 'العشاء': t.isha,
      };
      for (final e in times.entries) {
        rows.add(ListTile(
          title: Text(e.key),
          trailing: Text(TimeOfDay.fromDateTime(e.value.toLocal()).format(context)),
        ));
      }
      rows.add(Text('اتجاه القبلة: ${Qibla(place).direction.round()}° من الشمال'));
      rows.add(FilledButton(
          onPressed: () => open(context, CompassPage(Qibla(place).direction)),
          child: const Text('افتح بوصلة القبلة')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: ListView(padding: const EdgeInsets.all(16), children: rows),
    );
  }
}
