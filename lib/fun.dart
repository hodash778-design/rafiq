import 'lang.dart';
import 'more.dart';
import 'games.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'main.dart';

// الإجابة الصحيحة أولًا، وتُخلط عند العرض
const _levels = {
  'سهل': [
    ['كم عدد أركان الإسلام؟', 'خمسة', 'ستة', 'سبعة'],
    ['ما أول سورة في المصحف؟', 'الفاتحة', 'البقرة', 'العلق'],
    ['كم صلاة مفروضة في اليوم؟', 'خمس', 'ثلاث', 'سبع'],
    ['في أي شهر نصوم الفريضة؟', 'رمضان', 'شعبان', 'محرم'],
    ['أين الكعبة؟', 'مكة المكرمة', 'المدينة المنورة', 'القدس'],
  ],
  'متوسط': [
    ['كم عدد سور القرآن؟', '114', '110', '120'],
    ['ما أطول سورة؟', 'البقرة', 'آل عمران', 'النساء'],
    ['من النبي الذي ابتلعه الحوت؟', 'يونس', 'أيوب', 'إلياس'],
    ['من أول الخلفاء الراشدين؟', 'أبو بكر الصديق', 'عمر بن الخطاب', 'علي بن أبي طالب'],
    ['ما السورة التي لا تبدأ بالبسملة؟', 'التوبة', 'الأنفال', 'يونس'],
  ],
  'صعب': [
    ['ما السورة التي فيها بسملتان؟', 'النمل', 'النحل', 'النور'],
    ['كم عدد أجزاء القرآن؟', '30', '60', '28'],
    ['في أي غار نزل الوحي أول مرة؟', 'حراء', 'ثور', 'الكهف'],
    ['من الملقب بأمين الأمة؟', 'أبو عبيدة بن الجراح', 'الزبير بن العوام', 'سعد بن أبي وقاص'],
    ['ما أقصر سورة؟', 'الكوثر', 'الإخلاص', 'العصر'],
  ],
};

class RafiqQuiz extends StatefulWidget {
  const RafiqQuiz({super.key});
  @override
  State<RafiqQuiz> createState() => _RafiqQuizState();
}

class _RafiqQuizState extends State<RafiqQuiz> {
  String level = 'سهل';
  late List<List<String>> questions;
  late List<String> options;
  int index = 0, score = 0;

  @override
  void initState() {
    super.initState();
    start('سهل');
    asset('quran').then((q) {
      String name(int n) => '${q[n % q.length]['name']}';
      for (var n = 0; n < q.length - 1; n++) {
        final count = (q[n]['verses'] as List).length;
        fromQuran.add(['كم عدد آيات سورة ${name(n)}؟', '$count', '${count + 2}', '${count + 5}']);
        fromQuran.add(['ما السورة التي بعد سورة ${name(n)}؟', name(n + 1), name(n + 3), name(n + 5)]);
      }
      if (mounted) setState(() {});
    });
  }

  final fromQuran = <List<String>>[];

  void start(String l) {
    level = l;
    questions = l == 'المصحف' ? ([...fromQuran]..shuffle()).take(10).toList() : ([..._levels[l]!]..shuffle());
    index = score = 0;
    mix();
  }

  void mix() => options = questions[index].sublist(1)..shuffle();

  void answer(String a) => setState(() {
        if (a == questions[index][1]) score++;
        index++;
        if (index < questions.length) mix();
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('مسابقة رفيق', 'Rafiq Quiz'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<String>(
              segments: [for (final l in [..._levels.keys, 'المصحف']) ButtonSegment(value: l, label: Text(l))],
              selected: {level},
              onSelectionChanged: (v) => setState(() => start(v.first))),
          const SizedBox(height: 24),
          if (index < questions.length) ...[
            Text(questions[index][0], textAlign: TextAlign.center, style: const TextStyle(fontSize: 22)),
            for (final o in options) Card(child: ListTile(title: Text(o), onTap: () => answer(o))),
          ] else ...[
            Text('نتيجتك $score من ${questions.length}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 26)),
            FilledButton(onPressed: () => setState(() => start(level)), child: Text(tl('العب مرة أخرى'))),
          ],
        ]),
      );
}

const _icons = [Icons.mosque, Icons.star, Icons.park, Icons.local_florist, Icons.wb_sunny, Icons.nightlight_round, Icons.menu_book, Icons.water_drop];
const _colors = [Color(0xFF0A3D2E), Color(0xFFB8860B), Color(0xFF1F4E8C), Color(0xFF7B2D5B), Color(0xFF8C4A1F)];

Widget avatar(int i, [double r = 18]) => CircleAvatar(radius: r, backgroundColor: _colors[i ~/ 8], child: Icon(_icons[i % 8], size: r * 1.2, color: Colors.white));

Widget? myAvatar() {
  final photo = prefs.getString('photo'), i = prefs.getInt('avatar');
  if (photo != null) return CircleAvatar(radius: 18, backgroundImage: MemoryImage(base64Decode(photo)));
  return i == null ? null : avatar(i);
}

class Avatars extends StatelessWidget {
  const Avatars({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('اختر صورتك', 'Choose your picture'))),
        floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.photo),
            label: Text(tr('من الموبايل', 'From phone')),
            onPressed: () async {
              final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 300, imageQuality: 80);
              if (x == null) return;
              await prefs.setString('photo', base64Encode(await x.readAsBytes()));
              refresh.value++;
              if (context.mounted) Navigator.pop(context);
            }),
        body: GridView.count(crossAxisCount: 4, padding: const EdgeInsets.all(12), children: [
          for (var i = 0; i < 40; i++)
            IconButton(
                onPressed: () async {
                  await prefs.remove('photo');
                  await prefs.setInt('avatar', i);
                  refresh.value++;
                  if (context.mounted) Navigator.pop(context);
                },
                icon: avatar(i, 30)),
        ]),
      );
}
