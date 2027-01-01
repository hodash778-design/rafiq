import 'lang.dart';
import 'dart:convert';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:timezone/timezone.dart' as tz;
import 'extra.dart';
import 'main.dart';
import 'more.dart';
import 'pro.dart';
import 'plus.dart';

// تلاوات أحمد كاسب من أرشيف الإنترنت
class Kaseb extends StatefulWidget {
  const Kaseb({super.key});
  @override
  State<Kaseb> createState() => _KasebState();
}

class _KasebState extends State<Kaseb> {
  static const ids = ['112.1437271111111111111111111111111111111111111', '112.143727EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE'];
  late final data = load();
  Future<List<(String, Uri)>> load() async {
    final out = <String, Uri>{};
    final c = HttpClient();
    try {
      for (final id in ids) {
        final r = await (await c.getUrl(Uri.parse('https://archive.org/metadata/$id'))).close();
        final files = jsonDecode(await r.transform(utf8.decoder).join())['files'] as List? ?? [];
        for (final f in files) {
          final n = '${f['name']}';
          if (n.contains('كاسب') && (n.endsWith('.mp3') || n.endsWith('.ogg'))) {
            out[n.substring(0, n.length - 4)] = Uri(scheme: 'https', host: 'archive.org', pathSegments: ['download', id, ...n.split('/')]);
          }
        }
      }
    } finally {
      c.close();
    }
    if (out.isEmpty) throw Exception('empty');
    final q = await asset('quran') as List;
    int order(String n) {
      var best = 999, len = 0;
      for (var i = 0; i < q.length; i++) {
        final name = bare('${q[i]['name']}');
        if (name.length > len && bare(n).contains('سورة $name')) {
          best = i;
          len = name.length;
        }
      }
      return best;
    }
    return [for (final e in out.entries) (e.key, e.value)]..sort((a, b) => order(a.$1).compareTo(order(b.$1)));
  }

  @override
  Widget build(BuildContext context) => page(
      'الشيخ أحمد كاسب',
      FutureBuilder(
          future: data,
          builder: (_, s) {
            if (s.hasError) return Center(child: Text(tl('تعذر تحميل التلاوات، تأكد من الإنترنت')));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final l = s.data!;
            return ListView.builder(
                itemCount: l.length,
                itemBuilder: (_, i) => ListTile(
                    leading: const Icon(Icons.play_circle),
                    title: Text(l[i].$1),
                    trailing: IconButton(icon: const Icon(Icons.download), tooltip: tl('تحميل'), onPressed: () => launchUrl(l[i].$2, mode: LaunchMode.externalApplication)),
                    onTap: () async {
                      await quranPlayer.setAudioSource(ConcatenatingAudioSource(children: [for (final e in l) AudioSource.uri(e.$2, tag: MediaItem(id: e.$2.toString(), title: e.$1, artist: 'أحمد كاسب'))]), initialIndex: i);
                      quranPlayer.play();
                    }));
          }));
}

const beadShapes = <(String, ShapeBorder)>[
  ('كروية', CircleBorder()),
  ('مربعة', RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)))),
  ('مثمنة', BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12)))),
  ('نجمية', StarBorder(points: 8, innerRadiusRatio: .75)),
  ('بيضاوية', OvalBorder(eccentricity: .8)),
];

// خيط سبحة تتحرك حباته مع كل ضغطة
class Strand extends StatelessWidget {
  final int count;
  const Strand(this.count, {super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(valueListenable: refresh, builder: (context, _, __) => beads(context));

  Widget beads(BuildContext context) {
    final color = Color(prefs.getInt('bead') ?? 0xFF14A37F);
    return Column(children: [
      Text('$count', style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold)),
      SizedBox(
          height: 170,
          child: LayoutBuilder(
              builder: (_, box) => TweenAnimationBuilder<double>(
                  key: ValueKey(count),
                  tween: Tween(begin: count == 0 ? 1 : 0, end: 1),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeInOutCubic,
                  builder: (_, v, __) => Stack(children: [
                        for (var i = -1; i < 7; i++)
                          () {
                            var x = (i + v) * 40.0;
                            if (i >= 3) x += box.maxWidth - 280;
                            if (i == 2) x = 80 + v * (box.maxWidth - 240);
                            return Positioned(left: x, top: 110 - x * .25, child: Container(width: 40, height: 40, decoration: ShapeDecoration(shape: beadShapes[prefs.getInt('shape') ?? 0].$2, gradient: RadialGradient(center: const Alignment(-.4, -.4), colors: [Colors.white, color, Colors.black87], stops: const [0, .35, 1]))));
                          }()
                      ])))),
      Wrap(spacing: 6, children: [
        for (var k = 0; k < beadShapes.length; k++)
          ChoiceChip(label: Text(beadShapes[k].$1), selected: (prefs.getInt('shape') ?? 0) == k, onSelected: (_) async { await prefs.setInt('shape', k); refresh.value++; })
      ]),
      Wrap(children: [
        for (final c in [0xFF14A37F, 0xFFD4AF5A, 0xFFEEEEEE, 0xFF222222, 0xFF8E2C48, 0xFF2B5C9E])
          IconButton(icon: Icon(Icons.circle, color: Color(c)), onPressed: () async { await prefs.setInt('bead', c); refresh.value++; })
      ]),
    ]);
  }
}

// تذكير الورد: يبقى ظاهرًا على شاشة القفل حتى الضغط على «تجاهل»
Future<void> scheduleWird(int? minutes) async {
  await initNotes();
  await notes.cancel(400);
  if (minutes == null) {
    await prefs.remove('wirdAt');
    return;
  }
  if (!await allowed()) return;
  final now = DateTime.now();
  var time = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
  if (!time.isAfter(now)) time = time.add(const Duration(days: 1));
  await notes.zonedSchedule(
    400, 'وردك القرآني', 'اقرأ وردك اليوم', tz.TZDateTime.from(time, tz.UTC),
    const NotificationDetails(
        android: AndroidNotificationDetails('wird', 'الورد',
            importance: Importance.max, priority: Priority.max, ongoing: true, autoCancel: false,
            visibility: NotificationVisibility.public,
            actions: [AndroidNotificationAction('dismiss', 'تجاهل', cancelNotification: true)])),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    matchDateTimeComponents: DateTimeComponents.time,
    uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
  );
  await prefs.setInt('wirdAt', minutes);
}

const quranDuas = [(2, 201), (2, 286), (3, 8), (3, 16), (3, 147), (3, 193), (7, 23), (14, 40), (14, 41), (17, 24), (18, 10), (20, 25), (20, 114), (21, 87), (23, 97), (23, 118), (25, 74), (26, 83), (27, 19), (28, 24), (46, 15), (59, 10), (60, 4), (66, 8), (71, 28)];

class QuranDuas extends StatelessWidget {
  const QuranDuas({super.key});
  @override
  Widget build(BuildContext context) => page(
      'أدعية القرآن الكريم',
      loaded('quran', (q) => ListView(padding: const EdgeInsets.all(12), children: [
            for (final (s, v) in quranDuas)
              Card(child: Padding(padding: const EdgeInsets.all(14), child: SelectableText('${q[s - 1]['verses'][v - 1]['text']}\n[${q[s - 1]['name']}: $v]', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 22, height: 2.2))))
          ])));
}
