import 'lang.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class CompassPage extends StatefulWidget {
  final double qibla;
  const CompassPage(this.qibla, {super.key});
  @override
  State<CompassPage> createState() => _CompassState();
}

class _CompassState extends State<CompassPage> {
  final subs = <StreamSubscription>[];
  List<double>? g;
  double x = 0, y = 0;
  bool ready = false, failed = false;

  @override
  void initState() {
    super.initState();
    void fail(Object _) => setState(() => failed = true);
    subs.add(accelerometerEventStream().listen((e) => g = [e.x, e.y, e.z], onError: fail));
    subs.add(magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((m) {
      final a = g;
      if (a == null) return;
      final hx = m.y * a[2] - m.z * a[1], hy = m.z * a[0] - m.x * a[2], hz = m.x * a[1] - m.y * a[0];
      final h = sqrt(hx * hx + hy * hy + hz * hz), n = sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]);
      if (h < 0.1 || n < 0.1) return;
      final my = (a[2] * hx - a[0] * hz) / (n * h);
      final r = atan2(hy / h, my);
      setState(() {
        x = ready ? x * 0.85 + cos(r) * 0.15 : cos(r);
        y = ready ? y * 0.85 + sin(r) * 0.15 : sin(r);
        ready = true;
      });
    }, onError: fail));
  }

  @override
  void dispose() {
    for (final s in subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diff = (widget.qibla - atan2(y, x) * 180 / pi + 540) % 360 - 180;
    final ok = ready && diff.abs() < 5;
    return Scaffold(
      appBar: AppBar(title: Text(tl('بوصلة القبلة'))),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (failed)
            Text(tl('هذا الهاتف لا يوفر حساس البوصلة.'))
          else if (!ready)
            const CircularProgressIndicator()
          else
            Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(colors: [Color(0xFFFFF4D0), Color(0xFFD4AF5A)]),
                    border: Border.all(color: ok ? Colors.green : const Color(0xFF8A6D24), width: 10)),
                child: Stack(alignment: Alignment.center, children: [
                  for (final (label, angle) in [('ش', 0.0), ('ق', 90.0), ('ج', 180.0), ('غ', 270.0)])
                    Transform.rotate(angle: (angle - atan2(y, x) * 180 / pi) * pi / 180, child: Align(alignment: const Alignment(0, -.62), child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 20)))),
                  Transform.rotate(angle: diff * pi / 180, child: const Column(children: [Text('🕋', style: TextStyle(fontSize: 38)), Icon(Icons.arrow_upward, size: 90, color: Color(0xFF0A3D2E))])),
                ])),
          Text('القبلة ${widget.qibla.round()}° من الشمال', style: const TextStyle(fontSize: 20)),
          Padding(
            padding: EdgeInsets.all(20),
            child: Text(tl('ضع الهاتف أفقيًا بعيدًا عن المعادن، وحرّكه على شكل 8 للمعايرة. الاتجاه تقريبي (شمال مغناطيسي).'), textAlign: TextAlign.center),
          ),
        ]),
      ),
    );
  }
}
