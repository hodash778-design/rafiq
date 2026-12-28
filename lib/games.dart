import 'package:flutter/material.dart';
import 'fun.dart';
import 'main.dart';

String tr(String ar, String en) => prefs.getString('ui') == 'en' ? en : ar;

class Games extends StatelessWidget {
  const Games({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('ألعاب رفيق', 'Games'))),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          for (final (title, icon, page) in [
            (tr('المسابقة', 'Quiz'), Icons.quiz, const RafiqQuiz()),
            (tr('لعبة الذاكرة', 'Memory'), Icons.grid_view, const MemoryGame()),
            (tr('رتّب السور', 'Order the Surahs'), Icons.sort, const OrderGame()),
          ])
            Card(child: ListTile(leading: Icon(icon), title: Text(title), onTap: () => open(context, page))),
        ]),
      );
}

class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key});
  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  List<int> cards = [];
  final found = <int>{}, shown = <int>[];
  int tries = 0;

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    cards = [for (var i = 0; i < 8; i++) ...[i, i]]..shuffle();
    found.clear();
    shown.clear();
    tries = 0;
  }

  Future<void> tap(int i) async {
    if (shown.length == 2 || shown.contains(i) || found.contains(i)) return;
    setState(() => shown.add(i));
    if (shown.length < 2) return;
    tries++;
    final same = cards[shown[0]] == cards[shown[1]];
    if (!same) await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      if (same) found.addAll(shown);
      shown.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('لعبة الذاكرة', 'Memory'))),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          Text('${tr('المحاولات', 'Tries')}: $tries', textAlign: TextAlign.center),
          GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: [
            for (var i = 0; i < cards.length; i++)
              Card(child: InkWell(onTap: () => tap(i), child: Center(child: shown.contains(i) || found.contains(i) ? avatar(cards[i] * 5, 28) : const Icon(Icons.help_outline)))),
          ]),
          if (found.length == cards.length) FilledButton(onPressed: () => setState(reset), child: Text(tr('العب مرة أخرى', 'Play again'))),
        ]),
      );
}

const _surahs = ['الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف', 'الأنفال', 'التوبة', 'يونس', 'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه'];

class OrderGame extends StatefulWidget {
  const OrderGame({super.key});
  @override
  State<OrderGame> createState() => _OrderGameState();
}

class _OrderGameState extends State<OrderGame> {
  late List<String> left;
  String message = '';

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    left = ([..._surahs]..shuffle()).take(5).toList();
    message = tr('اختر السور بترتيب المصحف', 'Tap the surahs in Mushaf order');
  }

  void pick(String s) => setState(() {
        if (left.any((o) => _surahs.indexOf(o) < _surahs.indexOf(s))) {
          message = tr('فيه سورة قبلها', 'Another surah comes first');
        } else {
          left.remove(s);
          message = left.isEmpty ? tr('أحسنت!', 'Well done!') : tr('صح', 'Correct');
        }
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('رتّب السور', 'Order the Surahs'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20)),
          for (final s in left) Card(child: ListTile(title: Text(s), onTap: () => pick(s))),
          if (left.isEmpty) FilledButton(onPressed: () => setState(reset), child: Text(tr('العب مرة أخرى', 'Play again'))),
        ]),
      );
}
