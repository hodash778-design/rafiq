import 'lang.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'v14.dart';
import 'main.dart';
import 'setup.dart';

// رقم هذا الإصدار: يزيد مع كل APK جديد
const currentBuild = 24;

const _news = '''• إصلاح ضبط الأذان والصلاة على النبي
• رسائل أكثر وبدون تكرار، وزر لإيقاف الصوت
• تحميل تلاوات أحمد كاسب
• استوديو بخلفيتك وتوقيعك''';

class UpdateCheck extends StatefulWidget {
  const UpdateCheck({super.key});
  @override
  State<UpdateCheck> createState() => _UpdateState();
}

class _UpdateState extends State<UpdateCheck> {
  static bool asked = false;
  @override
  void initState() {
    super.initState();
    if (!asked) check();
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) askBattery(context); });
    // تظهر مرة واحدة بعد تثبيت هذا الإصدار
    if (prefs.getInt('whatsNew') != currentBuild) {
      prefs.setInt('whatsNew', currentBuild);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog(
            context: context,
            builder: (d) => AlertDialog(
                  title: Text(tl('الجديد في رفيق مسلم 1.2.1')),
                  content: const SingleChildScrollView(child: Text(_news)),
                  actions: [FilledButton(onPressed: () => Navigator.pop(d), child: Text(tl('ابدأ')))],
                ));
      });
    }
  }

  Future<void> check() async {
    asked = true;
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final r = await (await c.getUrl(Uri.parse('https://raw.githubusercontent.com/hodash778-design/rafiq/main/version.json'))).close();
      final info = jsonDecode(await r.transform(utf8.decoder).join());
      final build = info['build'] as int;
      var skipped = prefs.getInt('skipped');
      if (skipped != null && skipped <= currentBuild) {
        await prefs.remove('skipped');
        skipped = null;
      }
      if (build <= currentBuild || build == skipped || !mounted) return;
      final canSkip = skipped == null;
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (d) => PopScope(canPop: false, child: AlertDialog(
                title: Text(tl('فيه تحديث جديد لرفيق مسلم')),
                content: Text('${info['notes']}'),
                actions: [
                  if (canSkip)
                    TextButton(
                        onPressed: () {
                          prefs.setInt('skipped', build);
                          Navigator.pop(d);
                        },
                        child: Text(tl('تخطي هذا التحديث'))),
                  FilledButton(
                      onPressed: () {
                        launchUrl(Uri.parse(appLink), mode: LaunchMode.externalApplication);
                      },
                      child: Text(tl('حدّث الآن'))),
                ],
              )));
    } catch (_) {
      // بلا إنترنت: لا شيء
    } finally {
      c.close();
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
