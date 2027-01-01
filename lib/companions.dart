import 'lang.dart';
import 'games.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

const _ten = [
  ('أبو بكر الصديق', 'أول الخلفاء الراشدين، ورفيق النبي ﷺ في الهجرة.'),
  ('عمر بن الخطاب', 'الفاروق، ثاني الخلفاء الراشدين، واشتهر بالعدل.'),
  ('عثمان بن عفان', 'ذو النورين، ثالث الخلفاء، وجمع الناس على مصحف واحد.'),
  ('علي بن أبي طالب', 'ابن عم النبي ﷺ وزوج ابنته فاطمة، ورابع الخلفاء.'),
  ('طلحة بن عبيد الله', 'ثبت مع النبي ﷺ يوم أحد ووقاه بنفسه.'),
  ('الزبير بن العوام', 'حواريّ رسول الله ﷺ.'),
  ('عبد الرحمن بن عوف', 'التاجر المنفق في سبيل الله.'),
  ('سعد بن أبي وقاص', 'أول من رمى بسهم في الإسلام، وقائد القادسية.'),
  ('سعيد بن زيد', 'من السابقين إلى الإسلام.'),
  ('أبو عبيدة بن الجراح', 'أمين هذه الأمة.'),
];

class Companions extends StatefulWidget {
  const Companions({super.key});
  @override
  State<Companions> createState() => _CompanionsState();
}

class _CompanionsState extends State<Companions> {
  String q = '';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('العشرة المبشرون بالجنة', 'The Ten Promised Paradise'))),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          TextField(decoration: InputDecoration(labelText: tl('ابحث بالاسم')), onChanged: (v) => setState(() => q = v)),
          for (final (name, about) in _ten)
            if (name.contains(q)) Card(child: ListTile(title: Text(name), subtitle: Text(about))),
        ]),
      );
}

class Mosques extends StatelessWidget {
  const Mosques({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('المساجد القريبة', 'Nearby Mosques'))),
        body: Center(
            child: FilledButton.icon(
                icon: const Icon(Icons.map),
                label: Text(tr('افتح خرائط جوجل', 'Open Google Maps')),
                onPressed: () async {
                  // البحث حول موقعك الفعلي بدل موقع الشبكة التقريبي
                  var at = '';
                  try {
                    var p = await Geolocator.checkPermission();
                    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
                    final pos = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 15));
                    at = '/@${pos.latitude},${pos.longitude},16z';
                  } catch (_) {}
                  await launchUrl(Uri.parse('https://www.google.com/maps/search/${Uri.encodeComponent('مسجد')}$at'), mode: LaunchMode.externalApplication);
                })),
      );
}
