import 'lang.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'main.dart';

const green = Color(0xFF0A3D2E), deep = Color(0xFF062A20), gold = Color(0xFFD4AF5A), cream = Color(0xFFF7EFDA);

ThemeData _night() {
  const navy = Color(0xFF0B0F24), panel = Color(0xFF1C2244), moon = Color(0xFFA9BBEA);
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: moon, brightness: Brightness.dark).copyWith(primary: moon, onPrimary: navy, surface: navy),
    scaffoldBackgroundColor: navy,
    appBarTheme: const AppBarTheme(backgroundColor: panel, foregroundColor: moon, centerTitle: true),
    cardTheme: CardThemeData(color: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
  );
}

ThemeData appTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = prefs.getInt('bg') ?? 0;
  final style = prefs.getInt('theme') ?? 0;
  if (dark || style == 3) return _night();
  final scheme = ColorScheme.fromSeed(seedColor: green, brightness: b).copyWith(
      primary: dark ? gold : green, onPrimary: dark ? deep : cream, surface: dark ? deep : cream);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: gold, width: 1));
  final domes = RoundedRectangleBorder(borderRadius: const BorderRadius.vertical(top: Radius.circular(48), bottom: Radius.circular(14)), side: const BorderSide(color: gold, width: 1.5));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? deep : (bg != 0 ? Color(bg) : cream),
    appBarTheme: const AppBarTheme(
        backgroundColor: green,
        foregroundColor: gold,
        centerTitle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)))),
    cardTheme: CardThemeData(color: style == 1 ? const Color(0xFFE2F0E6) : const Color(0xFFFFFBF0), shape: style == 2 ? domes : shape, elevation: 2),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: cream, side: const BorderSide(color: gold))),
  );
}

class Header extends StatelessWidget {
  const Header({super.key});
  @override
  Widget build(BuildContext context) => Theme.of(context).brightness == Brightness.dark || prefs.getInt('theme') == 3
      ? const NightHeader()
      : Container(
        height: 200,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: gold, width: 2)),
        child: CustomPaint(
          painter: Skyline(),
          child: Column(children: [
            SizedBox(height: 14),
            Text(tl('رفيق مسلم'), style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.bold, fontFamily: 'AmiriQuran')),
            Text(tl('رفيقك في رحلتك إلى الله'), style: TextStyle(color: cream)),
          ]),
        ),
      );
}

// سماء ليلية وهلال ومسجد بقباب ومآذن
class Skyline extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [deep, Color(0xFF14604A)]).createShader(r));
    final dot = Paint()..color = const Color(0x40D4AF5A);
    for (var x = 20.0; x < s.width; x += 36) {
      for (var y = 18.0; y < s.height; y += 36) {
        canvas.drawCircle(Offset(x, y), 2, dot);
      }
    }
    final g = Paint()..color = gold;
    canvas.drawPath(
        Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: const Offset(44, 42), radius: 20)),
            Path()..addOval(Rect.fromCircle(center: const Offset(53, 36), radius: 18))),
        g);
    final w = s.width, h = s.height;
    void dome(double cx, double half, double height) {
      final base = h - 30;
      canvas.drawPath(
          Path()
            ..moveTo(cx - half, h)
            ..lineTo(cx - half, base)
            ..cubicTo(cx - half * 1.2, base - height * .7, cx - half * .2, base - height * .8, cx, base - height)
            ..cubicTo(cx + half * .2, base - height * .8, cx + half * 1.2, base - height * .7, cx + half, base)
            ..lineTo(cx + half, h)
            ..close(),
          g);
    }

    dome(w * .5, 46, 70);
    dome(w * .3, 24, 36);
    dome(w * .7, 24, 36);
    for (final x in [w * .12, w * .88]) {
      canvas.drawRect(Rect.fromLTWH(x - 6, h - 100, 12, 100), g);
      canvas.drawPath(Path()..moveTo(x - 9, h - 100)..lineTo(x, h - 126)..lineTo(x + 9, h - 100)..close(), g);
    }
    canvas.drawRect(Rect.fromLTWH(0, h - 16, w, 16), g);
  }

  @override
  bool shouldRepaint(Skyline old) => false;
}

class Tile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color color;
  final String? art;
  const Tile(this.title, this.icon, this.onTap, this.size, this.color, {this.art, super.key});
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(colors: [Color(0xFF146B52), deep]),
                    border: Border.all(color: gold, width: 1.5)),
                child: art == null ? Icon(icon, size: size, color: color) : Image.asset('assets/art/$art.png', width: size, height: size)),
            const SizedBox(height: 6),
            Text(title, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 13)),
          ]),
        ),
      );
}

class Beads extends StatelessWidget {
  final int count;
  const Beads(this.count, {super.key});
  @override
  Widget build(BuildContext context) {
    final lit = count == 0 ? 0 : (count - 1) % 33 + 1;
    return SizedBox(
        width: 270,
        height: 270,
        child: Stack(children: [
          Center(child: Text('$count\nمرة', textAlign: TextAlign.center, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold))),
          for (var i = 0; i < 33; i++)
            Positioned(
                left: 124 + 120 * cos(i * 2 * pi / 33 - pi / 2),
                top: 124 + 120 * sin(i * 2 * pi / 33 - pi / 2),
                child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(center: const Alignment(-.3, -.3), colors: i < lit ? const [Color(0xFFFFE7A3), Color(0xFF9C7A2B)] : const [Color(0xFF5FCB8E), deep])))),
        ]));
  }
}

class NightHeader extends StatelessWidget {
  const NightHeader({super.key});
  @override
  Widget build(BuildContext context) {
    const moon = Color(0xFFA9BBEA);
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        Column(children: [
          Text(tl('رفيق مسلم'), style: TextStyle(fontSize: 34, color: Colors.white, fontFamily: 'AmiriQuran')),
          Text(tl('طمأنينة الليل'), style: TextStyle(color: moon)),
        ]),
        Icon(Icons.nightlight_round, size: 70, color: Colors.white),
      ]),
      Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(border: Border.all(color: moon), borderRadius: BorderRadius.circular(18)),
          child: const Text('﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾\nالرعد: 28', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, height: 2, fontFamily: 'AmiriQuran'))),
    ]);
  }
}

// قبة بثلاثة أقواس كما في تصميم القباب
class DomeShape extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final w = s.width, h = s.height;
    return Path()
      ..moveTo(0, h)
      ..lineTo(0, h * .48)
      ..quadraticBezierTo(0, h * .24, w * .2, h * .24)
      ..cubicTo(w * .24, -h * .08, w * .76, -h * .08, w * .8, h * .24)
      ..quadraticBezierTo(w, h * .24, w, h * .48)
      ..lineTo(w, h)
      ..close();
  }

  @override
  bool shouldReclip(DomeShape old) => false;
}

typedef HomeItem = (String, IconData, String?, VoidCallback);

Widget _pic(IconData icon, String? art, double size, Color color) =>
    art == null ? Icon(icon, size: size, color: color) : Image.asset('assets/art/$art.png', width: size, height: size);

/// القباب: عمودان. الأخضر والليلي: قوائم
Widget themedHome(int style, bool night, List<HomeItem> items) {
  if (style == 2 && !night) {
    return GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 1.35,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final (title, icon, art, tap) in items)
            GestureDetector(
                onTap: tap,
                child: ClipPath(
                    clipper: DomeShape(),
                    child: Container(
                        color: gold,
                        padding: const EdgeInsets.all(2),
                        child: ClipPath(
                            clipper: DomeShape(),
                            child: Container(
                                color: green,
                                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                                  _pic(icon, art, 52, gold),
                                  Padding(padding: const EdgeInsets.all(8), child: Text(title, maxLines: 1, style: const TextStyle(color: cream, fontSize: 15))),
                                ])))))),
        ]);
  }
  const moon = Color(0xFFA9BBEA);
  return Column(children: [
    for (final (title, icon, art, tap) in items)
      Card(
          child: ListTile(
        onTap: tap,
        minTileHeight: 64,
        leading: night ? Container(width: 8, height: 40, decoration: BoxDecoration(color: moon, borderRadius: BorderRadius.circular(4))) : _pic(icon, art, 40, green),
        title: Text(title, textAlign: night ? TextAlign.start : TextAlign.center, style: TextStyle(fontSize: 20, color: night ? Colors.white : deep)),
        trailing: Icon(Icons.chevron_right, color: night ? moon : gold),
      )),
  ]);
}
