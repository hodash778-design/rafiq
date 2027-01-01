import 'lang.dart';
import 'package:flutter/material.dart';

const _guide = {
  'دعاء المذاكرة': '''﴿رَبِّ زِدْنِي عِلْمًا﴾ [طه: 114]
﴿رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي﴾ [طه: 25-26]
اللهم انفعني بما علمتني وعلمني ما ينفعني وزدني علمًا (الترمذي)
اللهم لا سهل إلا ما جعلته سهلًا (ابن حبان)
هذه أدعية عامة تناسب المذاكرة.''',
  'قيام الليل': '''وقته من بعد العشاء إلى الفجر، وأفضله الثلث الأخير.
يصلى ركعتين ركعتين: «صلاة الليل مثنى مثنى» متفق عليه.
اقرأ ما تيسر، وأطل السجود والدعاء، واختم بالوتر.''',
  'صلاة الوتر': '''أقله ركعة، ويصلى ثلاثًا أو خمسًا أو أكثر.
الثلاث: ركعتان ثم تسليم ثم ركعة، أو ثلاث متصلة بتشهد واحد في آخرها.
ويستحب دعاء القنوت في الركعة الأخيرة.''',
  'السنن والنوافل': '''الفجر: ركعتان قبلها.
الظهر: أربع قبلها وركعتان بعدها.
العصر: لا راتبة لها، ويستحب أربع قبلها.
المغرب: ركعتان بعدها.
العشاء: ركعتان بعدها.
الضحى: ركعتان فأكثر.''',
};

class Guide extends StatelessWidget {
  const Guide({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tl('دليل الصلاة والدعاء'))),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          for (final e in _guide.entries) Card(child: ExpansionTile(title: Text(e.key), childrenPadding: const EdgeInsets.all(16), children: [Text(e.value, style: const TextStyle(fontSize: 18, height: 2))])),
        ]),
      );
}
