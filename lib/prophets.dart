import 'searchable.dart';
import 'package:flutter/material.dart';
import 'main.dart';
import 'more.dart';
import 'v14.dart';
import 'stories2.dart';

// القصة: تمهيد قصير، ثم الآيات نفسها مع التفسير الميسر
const prophets = [
  ('آدم', 'أبو البشر، خلقه الله وعلّمه الأسماء، ثم تاب عليه.', 2, 30, 39),
  ('إدريس', 'وصفه الله بأنه صديق نبي ورفعه مكانًا عليًا.', 19, 56, 57),
  ('نوح', 'دعا قومه طويلًا، ونجاه الله ومن آمن في السفينة.', 11, 25, 48),
  ('هود', 'أرسله الله إلى قوم عاد.', 11, 50, 60),
  ('صالح', 'أرسله الله إلى ثمود، وآيته الناقة.', 11, 61, 68),
  ('إبراهيم', 'خليل الرحمن، حطم الأصنام ونجاه الله من النار.', 21, 51, 70),
  ('لوط', 'دعا قومه إلى الطهر، ونجاه الله وأهله إلا امرأته.', 11, 77, 83),
  ('إسماعيل', 'الغلام الحليم الصابر، وقصة الفداء.', 37, 99, 111),
  ('إسحاق', 'بشر الله به إبراهيم نبيًا من الصالحين.', 37, 112, 113),
  ('يعقوب', 'صبر صبرًا جميلًا على فقد ولديه.', 12, 83, 87),
  ('يوسف', 'من الرؤيا إلى البئر ثم إلى الملك.', 12, 4, 101),
  ('أيوب', 'ابتلي فصبر، فكشف الله ضره.', 21, 83, 84),
  ('شعيب', 'دعا أهل مدين إلى إيفاء الكيل والميزان.', 11, 84, 95),
  ('موسى', 'كليم الله، من ولادته إلى رسالته.', 28, 3, 35),
  ('هارون', 'وزير أخيه موسى، ونصح قومه في فتنة العجل.', 20, 90, 94),
  ('داود', 'آتاه الله الملك والزبور.', 38, 17, 26),
  ('سليمان', 'علّمه الله منطق الطير، وقصته مع ملكة سبأ.', 27, 15, 44),
  ('إلياس', 'دعا قومه إلى ترك عبادة بعل.', 37, 123, 132),
  ('اليسع وذو الكفل', 'ذكرهما الله من الأخيار.', 38, 48, 48),
  ('يونس', 'صاحب الحوت، نجاه تسبيحه.', 37, 139, 148),
  ('زكريا', 'دعا ربه على كبر فرزقه يحيى.', 19, 2, 11),
  ('يحيى', 'آتاه الله الحكم صبيًا.', 19, 12, 15),
  ('عيسى', 'ولد من غير أب بأمر الله، وتكلم في المهد، وهو عبد الله ورسوله.', 19, 16, 36),
  ('محمد ﷺ', 'خاتم النبيين. ولد بمكة، ونزل عليه الوحي في غار حراء، ثم هاجر إلى المدينة وبلّغ الرسالة.', 96, 1, 5),
];

class Prophets extends StatelessWidget {
  const Prophets({super.key});
  @override
  Widget build(BuildContext context) => page(
      'قصص الأنبياء',
      Searchable((match) => GridView.count(crossAxisCount: 3, padding: const EdgeInsets.all(8), children: [
        for (final p in prophets)
          if (match(p.$1))
          Card(child: InkWell(onTap: () => open(context, Story(p)), child: Center(child: Text(p.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)))))
      ])));
}

class Story extends StatelessWidget {
  final (String, String, int, int, int) p;
  const Story(this.p, {super.key});
  @override
  Widget build(BuildContext context) => page(
      p.$1,
      (stories[p.$1] ?? stories2[p.$1]) != null ? SingleChildScrollView(padding: const EdgeInsets.all(18), child: SelectableText((stories[p.$1] ?? stories2[p.$1])!, style: const TextStyle(fontSize: 20, height: 2.1))) : loaded('quran', (q) => loaded('quran_tf', (tf) => ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: p.$5 - p.$4 + 2,
          itemBuilder: (_, i) {
            if (i == 0) return Text(p.$2, style: const TextStyle(fontSize: 20, height: 2));
            final v = p.$4 + i - 2;
            return Card(
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(children: [
                      Text('${q[p.$3 - 1]['verses'][v]['text']} ﴿${v + 1}﴾', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 23, height: 2.1)),
                      Text('${tf[p.$3 - 1]['verses'][v]['translation']}', style: const TextStyle(height: 1.8)),
                    ])));
          }))));
}
