import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'main.dart';

bool get ramadanOn => prefs.getBool('rm_mode') ?? true;
final walls = [
  for (var i = 1; i <= 35; i++) 'assets/wall/$i.jpg',
  for (final n in ['1', '2', '3', '4', 'street', 'suhoor', 'iftar', 'taraweeh', 'mushaf', 'notebook', 'dawn', 'eid', 'scroll', 'library', 'night', 'mosque', 'family', 'kids', 'zakat']) 'assets/ramadan/$n.jpg',
];

class Wallpapers extends StatefulWidget {
  final bool pick;
  const Wallpapers({super.key, this.pick = false});
  @override
  State<Wallpapers> createState() => _WallpapersState();
}

class _WallpapersState extends State<Wallpapers> {
  void view(String a) => showDialog(context: context, builder: (d) => Dialog.fullscreen(child: Column(children: [
        Expanded(child: InteractiveViewer(child: Image.asset(a))),
        SafeArea(child: Wrap(spacing: 8, children: [
          FilledButton(onPressed: () async {
            final data = await rootBundle.load(a);
            await Share.shareXFiles([XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/jpeg', name: 'rafiq.jpg')]);
          }, child: const Text('مشاركة')),
          OutlinedButton(onPressed: () async {
            var msg = 'تم حفظ الصورة في المعرض';
            try {
              if (!await Gal.hasAccess()) await Gal.requestAccess();
              final data = await rootBundle.load(a);
              await Gal.putImageBytes(data.buffer.asUint8List(), name: 'rafiq_${DateTime.now().millisecondsSinceEpoch}');
            } catch (_) {
              msg = 'تعذر الحفظ، اسمح للتطبيق بالوصول للصور';
            }
            if (d.mounted) showDialog(context: d, builder: (_) => AlertDialog(content: Text(msg)));
          }, child: const Text('تحميل على الموبايل')),
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('رجوع')),
        ])),
      ])));

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('خلفيات إسلامية')),
      body: Column(children: [
        if (!widget.pick) SwitchListTile(title: const Text('زينة رمضان'), value: ramadanOn, onChanged: (v) async {
          await prefs.setBool('rm_mode', v);
          refresh.value++;
          setState(() {});
        }),
        Expanded(child: GridView.count(crossAxisCount: 3, childAspectRatio: .6, mainAxisSpacing: 6, crossAxisSpacing: 6, padding: const EdgeInsets.all(6), children: [
          for (final a in walls) InkWell(onTap: () => widget.pick ? Navigator.pop(context, a) : view(a), child: Image.asset(a, fit: BoxFit.cover, cacheWidth: 300)),
        ])),
      ]));
}

/// ترحيب رمضان عند الفتح
class Fx extends StatefulWidget {
  final Widget child;
  const Fx(this.child, {super.key});
  @override
  State<Fx> createState() => _FxState();
}

class _FxState extends State<Fx> {
  bool splash = ramadanOn;
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        widget.child,
        if (splash)
          IgnorePointer(child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 2500),
              onEnd: () => setState(() => splash = false),
              child: Container(
                  alignment: Alignment.center,
                  color: const Color(0xFF2A1245),
                  child: const Text('🌙\nرمضان كريم', textAlign: TextAlign.center, style: TextStyle(fontSize: 46, color: Color(0xFFFFE7A3), decoration: TextDecoration.none))),
              builder: (_, v, child) => Opacity(opacity: v < .7 ? 1 : (1 - v) / .3, child: child))),
      ]);
}

/// زينة رمضان المعلقة زي الشارع
class Garland extends StatelessWidget {
  const Garland({super.key});
  @override
  Widget build(BuildContext context) => const IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size(double.infinity, 70), painter: _GarlandPainter())));
}

class _GarlandPainter extends CustomPainter {
  const _GarlandPainter();
  @override
  void paint(Canvas c, Size s) {
    const colors = [Color(0xFFD32F2F), Color(0xFFF2B01E), Color(0xFF1E88E5), Color(0xFF2E7D32), Color(0xFF8E24AA)];
    final rope = Paint()..color = const Color(0xFFB8860B)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    final w = s.width / 3;
    var k = 0;
    for (var part = 0; part < 3; part++) {
      final x0 = part * w;
      c.drawPath(Path()..moveTo(x0, 2)..quadraticBezierTo(x0 + w / 2, 34, x0 + w, 2), rope);
      for (var n = 1; n < 7; n++) {
        final t = n / 7, x = x0 + w * t, y = 2 + 64 * t * (1 - t);
        c.drawPath(Path()..moveTo(x - 6, y)..lineTo(x + 6, y)..lineTo(x, y + 14)..close(), Paint()..color = colors[k++ % 5]);
      }
    }
    for (var n = 0; n < 4; n++) {
      final x = n == 0 ? 10.0 : n == 3 ? s.width - 10 : n * w;
      final gold = Paint()..color = const Color(0xFFD4AF5A);
      c.drawLine(Offset(x, 0), Offset(x, 32), rope);
      c.drawPath(Path()..moveTo(x - 9, 40)..lineTo(x, 30)..lineTo(x + 9, 40)..close(), gold);
      c.drawRRect(RRect.fromLTRBR(x - 7, 40, x + 7, 58, const Radius.circular(3)), Paint()..color = colors[n]);
      c.drawCircle(Offset(x, 49), 3.5, Paint()..color = const Color(0xFFFFF3B0));
      c.drawPath(Path()..moveTo(x - 9, 58)..lineTo(x + 9, 58)..lineTo(x, 66)..close(), gold);
    }
  }

  @override
  bool shouldRepaint(_GarlandPainter old) => false;
}
