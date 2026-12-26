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
      appBar: AppBar(title: const Text('بوصلة القبلة')),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (failed)
            const Text('هذا الهاتف لا يوفر حساس البوصلة.')
          else if (!ready)
            const CircularProgressIndicator()
          else
            Transform.rotate(
                angle: diff * pi / 180,
                child: Icon(Icons.navigation, size: 220, color: ok ? Colors.green : const Color(0xFFC9A23F))),
          Text('القبلة ${widget.qibla.round()}° من الشمال', style: const TextStyle(fontSize: 20)),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('ضع الهاتف أفقيًا بعيدًا عن المعادن، وحرّكه على شكل 8 للمعايرة. الاتجاه تقريبي (شمال مغناطيسي).', textAlign: TextAlign.center),
          ),
        ]),
      ),
    );
  }
}
