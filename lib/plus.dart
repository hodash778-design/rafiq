import 'lang.dart';
import 'package:url_launcher/url_launcher.dart';
import 'hsearch.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'library.dart';
import 'main.dart';
import 'more.dart';
import 'pro.dart';

// ضع هنا Web API Key من مشروع Firebase لتفعيل الدخول بالبريد
const firebaseKey = 'AIzaSyAhRUoZP8flH2LWp3XD4dn3jMmjMDUaPmM';

String bare(String s) => s.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '').replaceAll(RegExp('[أإآٱ]'), 'ا');

class HadithBook extends StatefulWidget {
  final String name, file;
  const HadithBook(this.name, this.file, {super.key});
  @override
  State<HadithBook> createState() => _BookState();
}

class _BookState extends State<HadithBook> {
  final search = TextEditingController();
  late final data = asset(widget.file).then((l) => [for (final x in l as List) ('$x', bare('$x'))]);
  @override
  Widget build(BuildContext context) => page(
      widget.name,
      Column(children: [
        TextField(controller: search, decoration: InputDecoration(labelText: tl('ابحث')), onChanged: (_) => setState(() {})),
        SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final t in ['الماء', 'عقوق', 'الجهاد', 'الصلاة', 'الصيام', 'الصدقة', 'العلم', 'الجار', 'التوبة', 'الدعاء', 'الجمعة'])
                Padding(padding: const EdgeInsets.all(4), child: ActionChip(label: Text(t), onPressed: () => setState(() => search.text = t)))
            ])),
        Expanded(
            child: FutureBuilder(
                future: data,
                builder: (_, s) {
                  if (!s.hasData) return const Center(child: CircularProgressIndicator());
                  final q = bare(search.text.trim());
                  final l = s.data!.where((e) => e.$2.contains(q)).toList();
                  return ListView.separated(
                      itemCount: l.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(children: [
                            SelectableText(l[i].$1, style: const TextStyle(fontSize: 18, height: 2)),
                            FavButton(l[i].$1, key: ValueKey(l[i].$1)),
                          ])));
                }))
      ]));
}

// أوامر محلية + Gemini عند إضافة مفتاح
class Rafiq extends StatefulWidget {
  const Rafiq({super.key});
  @override
  State<Rafiq> createState() => _RafiqState();
}

class _RafiqState extends State<Rafiq> {
  String answer = 'أنا رفيق. اسألني: وصلت فين؟ فاضل كام؟ أو عن أي قسم.';
  Widget? target;

  bool busy = false;
  final history = <Map>[];
  List<(String, Uri)> links = [];
  Uri google(String q) => Uri.https('www.google.com', '/search', {'q': q});
  void openUrl(Uri u) => launchUrl(u, mode: LaunchMode.externalApplication);

  Future<Map?> call(String key, List contents, bool search) async {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final r = await c.postUrl(Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent'));
      r.headers.contentType = ContentType.json;
      r.headers.set('x-goog-api-key', key);
      r.add(utf8.encode(jsonEncode({
        'systemInstruction': {'parts': [{'text': 'أنت «رفيق»، مساعد إسلامي ودود في تطبيق رفيق مسلم، طوّره محمود شعبان عبد المجيد (Mahmoud Shaaban Abdel Meguid). أجب بالعربية باختصار ودقة. لا تؤلف آيات أو أحاديث، واذكر المصدر. لا تُفتِ في المسائل الخاصة بل أحل إلى أهل العلم. إن لم تعرف فقل لا أعرف.'}]},
        'contents': contents,
        if (search) 'tools': [{'google_search': {}}],
      })));
      final res = await r.close().timeout(const Duration(seconds: 45));
      final body = await res.transform(utf8.decoder).join();
      return res.statusCode == 200 ? jsonDecode(body) as Map : null;
    } catch (_) {
      return null;
    } finally {
      c.close();
    }
  }

  Future<void> ask(String text, String key) async {
    if (busy) return;
    setState(() { busy = true; answer = 'رفيق يفكر…'; target = null; links = []; });
    final turn = {'role': 'user', 'parts': [{'text': text}]};
    var d = await call(key, [...history, turn], true);
    final searched = d != null;
    d ??= await call(key, [...history, turn], false);
    final cand = (d?['candidates'] as List?)?.firstOrNull as Map?;
    final out = (cand?['content']?['parts'] as List?)?.map((p) => p['text'] ?? '').join() ?? '';
    if (out.isNotEmpty) {
      history.addAll([turn, {'role': 'model', 'parts': [{'text': out}]}]);
      if (history.length > 10) history.removeRange(0, 2);
    }
    if (!mounted) return;
    setState(() {
      busy = false;
      answer = out.isEmpty ? 'تعذر الرد. راجع الإنترنت والمفتاح.' : '$out${searched ? '' : '\n\n(إجابة بدون بحث مباشر)'}';
      links = [
        for (final g in (cand?['groundingMetadata']?['groundingChunks'] as List? ?? []))
          if (g['web'] != null) ('${g['web']['title']}', Uri.parse('${g['web']['uri']}')),
        ('ابحث في جوجل', google(text)),
      ];
    });
  }

  Future<void> setKey() async {
    final c = TextEditingController(text: prefs.getString('gkey'));
    final v = await showDialog<String>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('مفتاح Gemini'),
              content: TextField(controller: c, obscureText: true),
              actions: [
                TextButton(onPressed: () => openUrl(Uri.parse('https://aistudio.google.com/apikey')), child: const Text('احصل على مفتاح')),
                TextButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('حفظ')),
              ],
            ));
    if (v != null) await prefs.setString('gkey', v);
  }

  void reply(String text) {
    final q = bare(text);
    final key = prefs.getString('gkey') ?? '';
    links = [('ابحث في جوجل', google(text))];
    if (key.isNotEmpty && !['وصلت', 'فاضل'].any((w) => q.contains(bare(w)))) {
      ask(text, key);
      return;
    }
    if (q.contains(bare('حديث'))) {
      open(context, HadithSearch(text.replaceAll('حديث', '').replaceAll('عن ', '')));
      return;
    }
    bool has(List<String> w) => w.any(q.contains);
    final p = (prefs.getInt('page') ?? 0) + 1;
    Widget? go;
    String a;
    final words = q.split(' ').where((w) => w.length > 2 && !['ما', 'هو', 'حكم', 'ايه', 'كيف'].contains(w)).toList();
    final hit = Ahkam.topics.entries.where((e) => words.any((w) => bare(e.key).contains(w.startsWith('ال') ? w.substring(2) : w))).toList();
    if (!has(['وصلت', 'فاضل']) && hit.isNotEmpty) {
      setState(() {
        answer = '${hit.first.key}\n\n${hit.first.value}';
        target = const Ahkam();
      });
      return;
    }
    if (has(['وصلت', 'فاضل', 'ختم', 'ورد'])) {
      final wirds = prefs.getStringList('wirds') ?? [];
      a = 'في المصحف: صفحة $p، وفاضل ${604 - p} صفحة.';
      for (final w in wirds) {
        final n = (prefs.getInt('w_$w') ?? 0) + 1;
        a += '\nورد "$w": صفحة $n، وفاضل ${604 - n}.';
      }
      a += '\nقال ﷺ: «اقرؤوا القرآن فإنه يأتي يوم القيامة شفيعًا لأصحابه» رواه مسلم.';
      go = const Wirds();
    } else if (has(['تسبيح', 'سبح', 'ذكر'])) {
      a = 'افتح المسبحة، وعدادك محفوظ لكل ذكر.';
      go = const Sebha();
    } else if (has(['قارئ', 'شيخ', 'استمع', 'تحميل'])) {
      a = 'من القراء: ابحث باسم الشيخ، واضغط السهم لتحميل السورة.';
      go = const Reciters();
    } else if (has(['حكم', 'وضو', 'صلاه', 'صلاة'])) {
      a = 'في قسم الأحكام بحث بالكلمة.';
      go = const Ahkam();
    } else if (has(['دعاء', 'ادعيه'])) {
      a = 'هذا قسم الأدعية.';
      go = const Duas();
    } else if (has(['اذان', 'تنبيه', 'لغه', 'خلفيه', 'خط'])) {
      a = 'من القائمة ☰ في الصفحة الرئيسية.';
    } else {
      a = 'لم أفهم. اكتب مثلًا: وصلت فين، تسبيح، قارئ، حكم، دعاء.';
    }
    setState(() {
      answer = a;
      target = go;
    });
  }

  @override
  Widget build(BuildContext context) => page(
      'رفيق',
      ListView(padding: const EdgeInsets.all(16), children: [
        Image.asset('assets/rafiq.png', height: 220),
        if (busy) const LinearProgressIndicator(),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: SelectableText(answer, style: const TextStyle(fontSize: 18, height: 1.8)))),
        if (target != null) FilledButton(onPressed: () => open(context, target!), child: Text(tl('افتح'))),
        for (final (t, u) in links) TextButton.icon(icon: const Icon(Icons.search), label: Text(t), onPressed: () => openUrl(u)),
        TextButton.icon(icon: const Icon(Icons.key), label: const Text('تفعيل الذكاء الاصطناعي'), onPressed: setKey),
        const Text('عند التفعيل تُرسل أسئلتك إلى Google. قد يخطئ الذكاء الاصطناعي، فراجع أهل العلم.', style: TextStyle(fontSize: 12)),
        TextField(onSubmitted: reply, decoration: InputDecoration(labelText: tl('اكتب سؤالك'))),
        Wrap(spacing: 8, children: [for (final t in ['وصلت فين؟', 'تسبيح', 'قارئ', 'حكم', 'دعاء']) ActionChip(label: Text(t), onPressed: () => reply(t))]),
      ]));
}

class Login extends StatefulWidget {
  final bool create;
  const Login({super.key, this.create = false});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController(), pass = TextEditingController();
  String message = '';
  bool busy = false;

  Future<void> send(String action, Map body) async {
    setState(() => busy = true);
    final c = HttpClient();
    var m = '';
    try {
      final req = await c.postUrl(Uri.parse('https://identitytoolkit.googleapis.com/v1/accounts:$action?key=$firebaseKey'));
      req.headers.contentType = ContentType.json;
      req.add(utf8.encode(jsonEncode(body)));
      final res = await req.close();
      final data = jsonDecode(await res.transform(utf8.decoder).join());
      if (res.statusCode != 200) {
        final code = '${data['error']['message']}';
        m = code.contains('INVALID_LOGIN') ? 'البريد أو كلمة السر غير صحيحة. لو أول مرة اضغط «حساب جديد».'
            : code.contains('EMAIL_EXISTS') ? 'البريد مسجل بالفعل، اضغط «دخول» أو «نسيت كلمة السر».'
            : code.contains('WEAK_PASSWORD') ? 'كلمة السر 6 حروف على الأقل.'
            : code.contains('OPERATION_NOT_ALLOWED') ? 'فعّل Email/Password في Firebase.'
            : 'لم تتم العملية: $code';
      } else if (action == 'sendOobCode') {
        m = 'لو البريد مسجل هيوصلك رابط. افتح الرسائل غير المرغوب فيها (Spam).';
      } else {
        await prefs.setString('email', data['email']);
        await prefs.setString('refresh', data['refreshToken']);
        m = 'تم الدخول';
      }
    } catch (_) {
      m = 'تأكد من الإنترنت';
    } finally {
      c.close();
    }
    if (mounted) {
      setState(() {
        message = m;
        busy = false;
      });
    }
  }

  Map get creds => {'email': email.text.trim(), 'password': pass.text, 'returnSecureToken': true};

  @override
  Widget build(BuildContext context) {
    final user = prefs.getString('email');
    return page(
        widget.create ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
        ListView(padding: const EdgeInsets.all(16), children: [
          if (user != null) ...[
            Text('مسجل باسم $user'),
            TextButton(onPressed: () async { await prefs.remove('email'); await prefs.remove('refresh'); setState(() {}); }, child: Text(tl('تسجيل الخروج'))),
          ] else if (widget.create) ...[
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: tl('البريد الجديد'))),
            TextField(controller: pass, obscureText: true, decoration: InputDecoration(labelText: tl('كلمة سر جديدة (6 حروف على الأقل)'))),
            const SizedBox(height: 12),
            FilledButton(onPressed: busy ? null : () => send('signUp', creds), child: Text(tl('إنشاء الحساب'))),
          ] else ...[
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: tl('البريد'))),
            TextField(controller: pass, obscureText: true, decoration: InputDecoration(labelText: tl('كلمة السر'))),
            const SizedBox(height: 12),
            FilledButton(onPressed: busy ? null : () => send('signInWithPassword', creds), child: Text(tl('دخول'))),
            OutlinedButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const Login(create: true))); setState(() {}); }, child: Text(tl('حساب جديد'))),
            TextButton(onPressed: busy ? null : () => send('sendOobCode', {'requestType': 'PASSWORD_RESET', 'email': email.text.trim()}), child: Text(tl('نسيت كلمة السر'))),
          ],
          Text(message),
        ]));
  }
}

// زخرفة إسلامية: نجوم ثمانية خفيفة فوق الخلفية
class Zakhrafa extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x14C9A23F);
    for (var x = 30.0; x < size.width + 60; x += 64) {
      for (var y = 30.0; y < size.height + 60; y += 64) {
        canvas.drawPath(
            Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: 11)),
                Path()..addOval(Rect.fromCircle(center: Offset(x + 6, y - 4), radius: 10))),
            paint);
        canvas.drawCircle(Offset(x + 32, y + 32), 2.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(Zakhrafa oldDelegate) => false;
}
