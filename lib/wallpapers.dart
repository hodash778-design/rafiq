import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'main.dart';

bool get ramadanOn => prefs.getBool('rm_mode') ?? true;
String get homeBg => prefs.getString('homeBg') ?? 'assets/wall/8.jpg';
final walls = [
  for (var i = 1; i <= 35; i++) 'assets/wall/$i.jpg',
  for (final n in ['1', '2', '3', '4', 'street', 'suhoor', 'iftar', 'taraweeh', 'mushaf', 'notebook', 'dawn', 'eid', 'scroll', 'library', 'night', 'mosque', 'family', 'kids', 'zakat']) 'assets/ramadan/$n.jpg',
];

ThemeData ramadanTheme() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF2C14E), brightness: Brightness.dark, surface: const Color(0xFF170A26)),
    scaffoldBackgroundColor: const Color(0xFF170A26),
    appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF2A1245), foregroundColor: Color(0xFFF2C14E), centerTitle: true),
    cardTheme: CardThemeData(color: const Color(0xE62A1245), shape: RoundedRectangleBorder(side: const BorderSide(color: Color(0x66F2C14E)), borderRadius: BorderRadius.circular(18))),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: Color(0xFF2A1245)));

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
            await prefs.setString('homeBg', a);
            refresh.value++;
            if (d.mounted) Navigator.pop(d);
          }, child: const Text('خلفية للرئيسية')),
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('رجوع')),
        ])),
      ])));

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('خلفيات إسلامية')),
      body: Column(children: [
        if (!widget.pick) SwitchListTile(title: const Text('شكل رمضان للتطبيق'), value: ramadanOn, onChanged: (v) async {
          await prefs.setBool('rm_mode', v);
          refresh.value++;
          setState(() {});
        }),
        Expanded(child: GridView.count(crossAxisCount: 3, childAspectRatio: .6, mainAxisSpacing: 6, crossAxisSpacing: 6, padding: const EdgeInsets.all(6), children: [
          for (final a in walls) InkWell(onTap: () => widget.pick ? Navigator.pop(context, a) : view(a), child: Image.asset(a, fit: BoxFit.cover, cacheWidth: 300)),
        ])),
      ]));
}

/// ترحيب رمضان عند الفتح، وفوانيس تختفي ببطء مع كل ضغطة
class Fx extends StatefulWidget {
  final Widget child;
  const Fx(this.child, {super.key});
  @override
  State<Fx> createState() => _FxState();
}

class _FxState extends State<Fx> {
  bool splash = ramadanOn;
  Offset down = Offset.zero;
  final taps = <(Key, Offset)>[];
  @override
  Widget build(BuildContext context) => Listener(
      onPointerDown: (e) => down = e.position,
      onPointerUp: (e) {
        if (ramadanOn && (e.position - down).distance < 12 && taps.length < 6) setState(() => taps.add((UniqueKey(), e.position)));
      },
      child: Stack(children: [
        widget.child,
        for (final (key, at) in taps)
          Positioned(key: key, left: at.dx - 14, top: at.dy - 34, child: IgnorePointer(child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: 0),
              duration: const Duration(milliseconds: 1200),
              onEnd: () => setState(() => taps.removeWhere((t) => t.$1 == key)),
              builder: (_, v, __) => Transform.translate(offset: Offset(0, -30 * (1 - v)), child: Opacity(opacity: v, child: const Text('🏮', style: TextStyle(fontSize: 26, decoration: TextDecoration.none))))))),
        if (splash)
          Positioned.fill(child: IgnorePointer(child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 3500),
              onEnd: () => setState(() => splash = false),
              builder: (_, v, __) => Opacity(
                  opacity: v < .75 ? 1 : (1 - v) * 4,
                  child: Container(
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(image: DecorationImage(image: AssetImage('assets/wall/1.jpg'), fit: BoxFit.cover)),
                      child: Transform.scale(scale: .7 + v * .4, child: const Text('🌙\nرمضان كريم', textAlign: TextAlign.center, style: TextStyle(fontSize: 46, color: Color(0xFFFFE7A3), decoration: TextDecoration.none, shadows: [Shadow(blurRadius: 14, color: Colors.black)])))))))),
      ]));
}
