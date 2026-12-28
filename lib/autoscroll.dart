import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'main.dart';

/// صفحة تتحرك وحدها لأسفل بالسرعة التي يختارها المستخدم
class AutoScrollPage extends StatefulWidget {
  final String title;
  final Widget Function(ScrollController) builder;
  const AutoScrollPage(this.title, this.builder, {super.key});
  @override
  State<AutoScrollPage> createState() => _AutoState();
}

class _AutoState extends State<AutoScrollPage> {
  final scroll = ScrollController();
  Timer? timer;
  double speed = prefs.getDouble('speed') ?? 1, offset = 0;

  void stop() {
    timer?.cancel();
    timer = null;
    WakelockPlus.disable();
    if (mounted) setState(() {});
  }

  void toggle() {
    if (timer != null) return stop();
    WakelockPlus.enable();
    offset = scroll.offset;
    timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!scroll.hasClients) return;
      // إن حرّك المستخدم الصفحة بيده نكمل من مكانه
      if ((scroll.offset - offset).abs() > 3) offset = scroll.offset;
      offset += speed * .3;
      final max = scroll.position.maxScrollExtent;
      scroll.jumpTo(offset > max ? max : offset);
      if (offset >= max) stop();
    });
    setState(() {});
  }

  @override
  void dispose() {
    timer?.cancel();
    WakelockPlus.disable();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: widget.builder(scroll),
      bottomNavigationBar: SafeArea(
          child: SizedBox(
              height: 64,
              child: Row(children: [
                IconButton(iconSize: 40, icon: Icon(timer == null ? Icons.play_circle : Icons.pause_circle), onPressed: toggle),
                Expanded(
                    child: Slider(
                        min: 0.3,
                        max: 4,
                        value: speed,
                        onChanged: (v) {
                          prefs.setDouble('speed', v);
                          setState(() => speed = v);
                        })),
              ]))));
}
