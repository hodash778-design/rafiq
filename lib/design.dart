import 'dart:math';
import 'package:flutter/material.dart';
import 'main.dart';

const green = Color(0xFF0A3D2E), deep = Color(0xFF062A20), gold = Color(0xFFD4AF5A), cream = Color(0xFFF7EFDA);

ThemeData appTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = prefs.getInt('bg') ?? 0;
  final scheme = ColorScheme.fromSeed(seedColor: green, brightness: b).copyWith(
      primary: dark ? gold : green, onPrimary: dark ? deep : cream, surface: dark ? deep : cream);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: gold, width: 1));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? deep : (bg != 0 ? Color(bg) : cream),
    appBarTheme: const AppBarTheme(
        backgroundColor: green,
        foregroundColor: gold,
        centerTitle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)))),
    cardTheme: CardThemeData(color: dark ? green : const Color(0xFFFFFBF0), shape: shape, elevation: 2),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: cream, side: const BorderSide(color: gold))),
  );
}

class Header extends StatelessWidget {
  const Header({super.key});
  @override
  Widget build(BuildContext context) => Container(
        height: 200,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: gold, width: 2)),
        child: CustomPaint(
          painter: Skyline(),
          child: const Column(children: [
            SizedBox(height: 14),
            Text('رفيق مسلم', style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.bold, fontFamily: 'AmiriQuran')),
            Text('رفيقك في رحلتك إلى الله', style: TextStyle(color: cream)),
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
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x1AD4AF5A);
    for (var x = 24.0; x < s.width; x += 48) {
      for (var y = 24.0; y < s.height; y += 48) {
        final star = Path();
        for (var i = 0; i < 16; i++) {
          final a = i * pi / 8, d = i.isEven ? 22.0 : 12.0;
          final p = Offset(x + d * cos(a), y + d * sin(a));
          i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(star..close(), line);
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
  const Tile(this.title, this.icon, this.onTap, this.size, this.color, {super.key});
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
                child: Icon(icon, size: size, color: color)),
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
