import 'lang.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main.dart';

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});
  @override
  State<TasbihPage> createState() => _TasbihState();
}

class _TasbihState extends State<TasbihPage> {
  static const list = [
    'سبحان الله', 'الحمد لله', 'الله أكبر', 'لا إله إلا الله',
    'أستغفر الله', 'اللهم صل وسلم على نبينا محمد'
  ];
  String zekr = list.first;
  int get count => prefs.getInt('t_$zekr') ?? 0;
  Future<void> save(int v) async {
    await prefs.setInt('t_$zekr', v);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tl('السبحة'))),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            DropdownButton<String>(
              value: zekr,
              items: [for (final z in list) DropdownMenuItem(value: z, child: Text(z))],
              onChanged: (v) => setState(() => zekr = v!),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                  shape: const CircleBorder(), fixedSize: const Size(220, 220)),
              onPressed: () {
                HapticFeedback.lightImpact();
                save(count + 1);
              },
              child: Text('$count', style: const TextStyle(fontSize: 56)),
            ),
            TextButton(onPressed: () => save(0), child: Text(tl('تصفير'))),
          ]),
        ),
      );
}
