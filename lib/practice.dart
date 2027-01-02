import 'lang.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'extra2.dart';
import 'main.dart';
import 'more.dart';
import 'plus.dart';
import 'pro.dart';
import 'v14.dart';

class Practice extends StatefulWidget {
  final int surah, verse;
  final String text;
  const Practice(this.surah, this.verse, this.text, {super.key});
  @override
  State<Practice> createState() => _PracticeState();
}

class _PracticeState extends State<Practice> {
  final recorder = AudioRecorder();
  final typed = TextEditingController();
  bool recording = false;
  String? file;
  String note = '';
  List<(String, bool)>? result;

  @override
  void dispose() {
    recorder.dispose();
    super.dispose();
  }

  Future<void> record() async {
    try {
      if (recording) {
        final path = await recorder.stop();
        setState(() {
          recording = false;
          file = path;
        });
        return;
      }
      if (!await recorder.hasPermission()) {
        setState(() => note = 'اسمح للتطبيق باستخدام الميكروفون');
        return;
      }
      await quranPlayer.stop();
      final dir = await getTemporaryDirectory();
      await recorder.start(const RecordConfig(), path: '${dir.path}/tilawa_${DateTime.now().millisecondsSinceEpoch}.m4a');
      setState(() {
        recording = true;
        note = '';
      });
    } catch (e) {
      setState(() => note = 'تعذر التسجيل: $e');
    }
  }

  Future<void> mine() async {
    await quranPlayer.setAudioSource(AudioSource.file(file!, tag: MediaItem(id: file!, title: 'تسجيلي')));
    quranPlayer.play();
  }

  // مقارنة كلمة بكلمة مع نص الآية الإملائي
  Future<void> check() async {
    final all = await asset('simple') as List;
    final right = '${all.firstWhere((x) => x[0] == widget.surah && x[1] == widget.verse)[2]}'.split(' ').where((w) => bare(w).isNotEmpty).toList();
    final a = [for (final w in right) bare(w)];
    final b = bare(typed.text.trim()).split(RegExp(r'\s+'));
    final t = List.generate(a.length + 1, (_) => List.filled(b.length + 1, 0));
    for (var i = a.length - 1; i >= 0; i--) {
      for (var j = b.length - 1; j >= 0; j--) {
        t[i][j] = a[i] == b[j] ? t[i + 1][j + 1] + 1 : max(t[i + 1][j], t[i][j + 1]);
      }
    }
    final out = <(String, bool)>[];
    var i = 0, j = 0;
    while (i < a.length) {
      if (j < b.length && a[i] == b[j]) {
        out.add((right[i++], true));
        j++;
      } else if (j < b.length && t[i][j + 1] >= t[i + 1][j]) {
        j++;
      } else {
        out.add((right[i++], false));
      }
    }
    setState(() {
      result = out;
      final extra = b.where((w) => w.isNotEmpty).length - out.where((x) => x.$2).length;
      note = out.every((x) => x.$2) && extra == 0 ? 'ممتاز، كتابتك صحيحة' : 'الأحمر كلمة ناقصة أو خطأ. كلمات زائدة أو مغلوطة كتبتها: $extra';
    });
  }

  @override
  Widget build(BuildContext context) => page(
      'سجّل وقارن • آية ${widget.verse}',
      ListView(padding: const EdgeInsets.all(16), children: [
        ExpansionTile(title: Text(tl('إظهار الآية')), children: [Text(widget.text, textAlign: TextAlign.center, style: quranStyle)]),
        FilledButton.icon(onPressed: () => ayahSheet(context, widget.surah, widget.verse), icon: const Icon(Icons.volume_up), label: Text(tl('1. اسمع القارئ'))),
        FilledButton.icon(onPressed: record, icon: Icon(recording ? Icons.stop : Icons.mic), label: Text(recording ? 'أوقف التسجيل' : '2. سجّل تلاوتك')),
        OutlinedButton.icon(onPressed: file == null ? null : mine, icon: const Icon(Icons.play_arrow), label: Text(tl('3. اسمع تسجيلك وقارن'))),
        const Divider(height: 32),
        TextField(controller: typed, maxLines: 4, decoration: InputDecoration(labelText: tl('أو اكتب الآية من حفظك بالإملاء العادي'))),
        OutlinedButton(onPressed: check, child: Text(tl('صحّح كتابتي'))),
        if (result != null) Wrap(spacing: 6, children: [for (final (w, ok) in result!) Text(w, style: TextStyle(fontSize: 24, color: ok ? Colors.green : Colors.red))]),
        Text(note, textAlign: TextAlign.center),
      ]));
}

// ===== آية اليوم والمصادر =====
class DailyVerse extends StatelessWidget {
  const DailyVerse({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: Future.wait([asset('quran'), asset('quran_tf')]),
      builder: (_, s) {
        if (!s.hasData) return const SizedBox();
        final q = s.data![0] as List, tf = s.data![1] as List;
        var n = DateTime.now().difference(DateTime(2026)).inDays.abs() * 37 % 6236, c = 0;
        while (n >= (q[c]['verses'] as List).length) {
          n -= (q[c]['verses'] as List).length;
          c++;
        }
        final text = '${q[c]['verses'][n]['text']}\n[${q[c]['name']}: ${n + 1}]';
        return Card(
            child: ExpansionTile(
                title: Text(tl('آية اليوم')),
                subtitle: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 20, height: 2)),
                children: [Padding(padding: const EdgeInsets.all(14), child: Text('${tf[c]['verses'][n]['translation']}', style: const TextStyle(height: 1.9)))]));
      });
}

class Sources extends StatelessWidget {
  const Sources({super.key});
  static const items = [
    ('مطوّر التطبيق', 'محمود شعبان عبد المجيد\nMahmoud Shaaban Abdel Meguid'),
    ('نص القرآن', 'مكتبة quran-json، ونص البحث والتصحيح من fawazahmed0/quran-api'),
    ('التفسير', 'التفسير الميسر من spa5k/tafsir_api'),
    ('الحديث', 'fawazahmed0/hadith-api، وAhmedBaset/hadith-json لمسند أحمد (مختارات) ورياض الصالحين والأدب المفرد'),
    ('الأذكار', 'حزمة azkar المفتوحة'),
    ('التلاوات والإذاعات', 'mp3quran.net و everyayah.com، وأحمد كاسب من archive.org، وإذاعة القاهرة عبر radiojar'),
    ('التجويد الملون', 'alquran.cloud'),
    ('الأحكام والقصص والسيرة', 'ملخصات كُتبت للتطبيق؛ للمسائل الخاصة اسأل أهل العلم'),
    ('الخصوصية', 'الإعدادات والتقدم والتسجيلات على هاتفك. البريد وكلمة السر تُرسل إلى Firebase عند استخدام الحساب فقط، ومشاركاتك في المنتدى تُحفظ في Firestore.'),
  ];
  @override
  Widget build(BuildContext context) => page('المصادر والخصوصية', ListView(children: [for (final (a, b) in items) ListTile(title: Text(a), subtitle: Text(b))]));
}
