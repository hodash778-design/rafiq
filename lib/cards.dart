import 'lang.dart';
import 'package:flutter/material.dart';
import 'more.dart';

const gradients = [
  [Color(0xFF0A3D2E), Color(0xFF041C15)], [Color(0xFF10254A), Color(0xFF050B1C)], [Color(0xFF4A1028), Color(0xFF1C0510)],
  [Color(0xFF2A0E37), Color(0xFF6B2D5C)], [Color(0xFF0B486B), Color(0xFF3B8686)], [Color(0xFF232526), Color(0xFF414345)],
  [Color(0xFF1A2A6C), Color(0xFFB21F1F)], [Color(0xFF614385), Color(0xFF516395)], [Color(0xFF134E5E), Color(0xFF71B280)],
  [Color(0xFF3E2723), Color(0xFF8D6E63)], [Color(0xFF000428), Color(0xFF004E92)], [Color(0xFF9C7A2B), Color(0xFF3A2A08)],
  [Color(0xFF0F2027), Color(0xFF2C5364)], [Color(0xFF41295A), Color(0xFF2F0743)], [Color(0xFF355C7D), Color(0xFF6C5B7B)],
  [Color(0xFF1D4350), Color(0xFFA43931)], [Color(0xFF16222A), Color(0xFF3A6073)], [Color(0xFF5D4157), Color(0xFF3B6062)],
  [Color(0xFF283048), Color(0xFF859398)], [Color(0xFF870000), Color(0xFF190A05)], [Color(0xFF004D40), Color(0xFF00897B)],
  [Color(0xFF603813), Color(0xFFB29F94)], [Color(0xFF12100E), Color(0xFF2B4162)], [Color(0xFF373B44), Color(0xFF4286F4)],
];
const inks = [Colors.white, Color(0xFFD4AF5A), Colors.black, Color(0xFF9FE0B5), Color(0xFFFFF1C1), Color(0xFFA9D6FF), Color(0xFFFFC1CC), Color(0xFF0A3D2E)];
const ornaments = ['☪', '۞', '✦', '❁', ''];
const shapes = {'حر': null, 'انستجرام مربع': 1.0, 'انستجرام طولي': 4 / 5, 'حالة واتساب': 9 / 16, 'فيسبوك': 1.91, 'خلفية هاتف': 9 / 19.5, 'مخصص': null};
const occasions = [
  ('رمضان', 'رمضان كريم\nتقبل الله منا ومنكم', 'street'),
  ('العيد', 'عيد مبارك\nتقبل الله طاعتكم', 'eid'),
  ('الجمعة', 'جمعة مباركة\nأكثروا من الصلاة على النبي ﷺ', 'mosque'),
  ('العشر الأواخر', 'العشر الأواخر\nشدوا المئزر وأحيوا الليل', 'taraweeh'),
  ('ليلة القدر', 'اللهم إنك عفو تحب العفو فاعف عني', 'night'),
  ('الأذكار', 'سبحان الله وبحمده\nسبحان الله العظيم', 'dawn'),
  ('الصلاة على النبي', 'اللهم صل وسلم على نبينا محمد ﷺ', 'mushaf'),
];
const greetings = ['رمضان كريم\nكل عام وأنتم بخير', 'مبارك عليكم الشهر\nأعاننا الله وإياكم على صيامه وقيامه', 'اللهم أهله علينا بالأمن والإيمان\nرمضان مبارك', 'بلّغنا الله وإياكم رمضان\nوتقبل منا ومنكم', 'كل رمضان وأنتم إلى الله أقرب', 'رمضان شهر القرآن\nجعلنا الله وإياكم من أهله', 'رمضان مبارك عليك وعلى أهلك', 'أهلًا رمضان، شهر الخير والبركة', 'تقبل الله صيامكم وقيامكم', 'جعله الله شهر رحمة ومغفرة لكم', 'صومًا مقبولًا وإفطارًا شهيًا', 'أعاده الله عليكم بالصحة والعافية', 'كل عام وأنتم بخير وإيمان', 'رمضان جمعنا على الطاعة', 'اللهم بارك لنا في رمضان', 'فانوسك منور ورمضانك مبارك', 'نسأل الله لكم العتق من النار', 'عيدكم مبارك مقدمًا وصومكم مقبول', 'رمضان فرصة جديدة للقلوب', 'دعوة حلوة لك مع أذان المغرب', 'لا تنسونا من صالح دعائكم', 'ليلة قدر مباركة', 'جمعة رمضانية مباركة', 'سحور مبارك'];
const duas = ['سُبْحَانَ اللَّهِ وَبِحَمْدِهِ\nسُبْحَانَ اللَّهِ الْعَظِيمِ', 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ', 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي', 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', 'الحمد لله رب العالمين', 'لا إله إلا الله وحده لا شريك له', 'سبحان الله والحمد لله ولا إله إلا الله والله أكبر', 'اللهم إني أسألك الهدى والتقى والعفاف والغنى', 'اللهم أعني على ذكرك وشكرك وحسن عبادتك', 'يا مقلب القلوب ثبت قلبي على دينك', 'اللهم إني أسألك العفو والعافية', 'رضيت بالله ربًا وبالإسلام دينًا وبمحمد نبيًا', 'حسبي الله لا إله إلا هو عليه توكلت', 'اللهم إني أعوذ بك من الهم والحزن', 'اللهم إنا نسألك الجنة ونعوذ بك من النار', 'اللهم تقبل صيامنا وقيامنا', 'اللهم ارحم موتانا واشف مرضانا', 'اللهم اكفني بحلالك عن حرامك', 'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار'];
const patterns = ['بدون', 'نجوم', 'مسجد', 'فوانيس', 'زخرفة'];
const frames = ['ذهبي', 'مزدوج', 'عريض', 'أبيض', 'بدون'];

/// رسومات الخلفية، ترسم خلف النص
class Art extends CustomPainter {
  final int kind;
  const Art(this.kind);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = const Color(0x55F2C14E);
    final line = Paint()..color = const Color(0x44F2C14E)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    final w = s.width, h = s.height;
    if (kind == 1) {
      for (var i = 0; i < 60; i++) {
        c.drawCircle(Offset((i * 73.7) % w, (i * 41.3) % h), 1.0 + i % 3, p);
      }
    } else if (kind == 2) {
      c.drawRect(Rect.fromLTWH(0, h - 24, w, 24), p);
      c.drawOval(Rect.fromLTWH(w * .32, h - 70, w * .36, 92), p);
      for (final x in [w * .12, w * .84]) {
        c.drawRect(Rect.fromLTWH(x, h - 96, 14, 96), p);
        c.drawCircle(Offset(x + 7, h - 96), 10, p);
      }
    } else if (kind == 3) {
      for (final (x, y) in [(w * .12, 46.0), (w * .88, 46.0), (w * .22, 24.0), (w * .78, 24.0)]) {
        c.drawLine(Offset(x, 0), Offset(x, y), line);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y + 16), width: 18, height: 30), const Radius.circular(8)), p);
      }
    } else if (kind == 4) {
      for (var x = 0.0; x <= w + 40; x += 40) {
        for (var y = 0.0; y <= h + 40; y += 40) {
          c.drawCircle(Offset(x, y), 20, line);
        }
      }
    }
  }

  @override
  bool shouldRepaint(Art old) => old.kind != kind;
}

Border? frameBorder(int f) => switch (f) {
      0 => Border.all(color: const Color(0xFFD4AF5A), width: 6),
      1 => Border.all(color: const Color(0xFFD4AF5A), width: 9, style: BorderStyle.solid),
      2 => Border.all(color: const Color(0xFF9C7A2B), width: 16),
      3 => Border.all(color: Colors.white, width: 5),
      _ => null,
    };

const _picks = [(2, 152), (2, 186), (2, 286), (3, 139), (3, 173), (9, 51), (12, 87), (13, 28), (14, 7), (20, 25), (20, 114), (21, 87), (39, 53), (40, 60), (50, 16), (65, 2), (65, 3), (93, 5), (94, 5), (94, 6), (2, 45), (2, 153), (2, 155), (2, 201), (2, 216), (2, 255), (2, 261), (2, 286), (3, 8), (3, 26), (3, 133), (3, 134), (3, 139), (3, 159), (3, 173), (3, 185), (3, 190), (3, 200), (4, 28), (4, 110), (5, 2), (6, 162), (7, 23), (7, 56), (7, 156), (7, 199), (7, 204), (8, 2), (8, 46), (9, 40), (9, 51), (9, 119), (10, 57), (10, 62), (11, 88), (11, 114), (11, 115), (12, 87), (12, 90), (13, 11), (13, 28), (14, 7), (14, 40), (14, 41), (15, 49), (16, 90), (16, 97), (16, 128), (17, 9), (17, 23), (17, 24), (17, 80), (17, 82), (18, 10), (18, 46), (20, 25), (20, 46), (20, 114), (21, 35), (21, 83), (21, 87), (23, 1), (23, 118), (24, 35), (25, 63), (25, 74), (26, 80), (27, 19), (27, 62), (28, 24), (29, 45), (29, 69), (30, 21), (31, 17), (33, 41), (33, 56), (35, 5), (39, 10), (39, 53), (40, 44), (40, 60), (41, 30), (41, 34), (42, 19), (47, 7), (48, 4), (49, 10), (49, 13), (50, 16), (51, 56), (53, 39), (55, 13), (55, 60), (57, 4), (58, 11), (59, 18), (59, 22), (64, 11), (65, 2), (65, 3), (67, 2), (73, 8), (87, 14), (89, 27), (93, 3), (93, 5), (94, 5), (94, 6), (99, 7), (103, 3), (108, 1), (112, 1)];

/// آيات مقترحة من ملف المصحف المرفق
Future<String?> pickVerse(BuildContext context) async {
  final q = await asset('quran') as List;
  if (!context.mounted) return null;
  final list = [for (final (s, a) in {..._picks}) '﴿${q[s - 1]['verses'][a - 1]['text']}﴾\n[${q[s - 1]['name']}: $a]'];
  return showDialog<String>(
      context: context,
      builder: (d) => SimpleDialog(title: Text(tl('آيات مقترحة')), children: [
            for (final v in list) SimpleDialogOption(onPressed: () => Navigator.pop(d, v), child: Text(v, style: const TextStyle(fontFamily: 'AmiriQuran', height: 2))),
          ]));
}

/// ملصقات مرسومة: d0 هلال، d1 فانوس، d2 نجمة ثمانية، d3 قبة
Widget sticker(String id) => id.startsWith('d') && id.length == 2
    ? CustomPaint(size: const Size(64, 80), painter: Shape(int.parse(id[1])))
    : Text(id, style: const TextStyle(fontSize: 40));

class Shape extends CustomPainter {
  final int kind;
  const Shape(this.kind);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final gold = Paint()..shader = const LinearGradient(colors: [Color(0xFFFFE7A3), Color(0xFFB8860B)]).createShader(Offset.zero & s);
    if (kind == 0) {
      final moon = Path()..addOval(Rect.fromCircle(center: Offset(w * .5, h * .5), radius: w * .45));
      final cut = Path()..addOval(Rect.fromCircle(center: Offset(w * .68, h * .42), radius: w * .38));
      c.drawPath(Path.combine(PathOperation.difference, moon, cut), gold);
    } else if (kind == 1) {
      c.drawRect(Rect.fromLTWH(w * .48, 0, w * .04, h * .18), gold);
      c.drawPath(Path()..moveTo(w * .2, h * .34)..quadraticBezierTo(w * .5, h * .05, w * .8, h * .34)..close(), gold);
      c.drawRRect(RRect.fromLTRBR(w * .24, h * .36, w * .76, h * .82, const Radius.circular(8)), gold);
      c.drawOval(Rect.fromLTWH(w * .36, h * .44, w * .28, h * .3), Paint()..color = const Color(0xFFFFF8DC));
      c.drawPath(Path()..moveTo(w * .28, h * .84)..lineTo(w * .72, h * .84)..lineTo(w * .5, h)..close(), gold);
    } else if (kind == 2) {
      final side = w * .62;
      final square = Rect.fromCenter(center: Offset(w / 2, h / 2), width: side, height: side);
      c.drawRect(square, gold);
      c.save();
      c.translate(w / 2, h / 2);
      c.rotate(0.785398);
      c.translate(-w / 2, -h / 2);
      c.drawRect(square, gold);
      c.restore();
    } else {
      c.drawPath(Path()..moveTo(w * .08, h)..lineTo(w * .08, h * .65)..cubicTo(w * .02, h * .35, w * .42, h * .32, w * .5, h * .12)..cubicTo(w * .58, h * .32, w * .98, h * .35, w * .92, h * .65)..lineTo(w * .92, h)..close(), gold);
    }
  }

  @override
  bool shouldRepaint(Shape old) => old.kind != kind;
}
