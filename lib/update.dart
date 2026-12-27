import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'v14.dart';

// رقم هذا الإصدار: يزيد مع كل APK جديد
const currentBuild = 21;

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
  }

  Future<void> check() async {
    asked = true;
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final r = await (await c.getUrl(Uri.parse('https://raw.githubusercontent.com/hodash778-design/rafiq/main/version.json'))).close();
      final info = jsonDecode(await r.transform(utf8.decoder).join());
      if ((info['build'] as int) <= currentBuild || !mounted) return;
      showDialog(
          context: context,
          builder: (d) => AlertDialog(
                title: const Text('فيه تحديث جديد لرفيق مسلم'),
                content: Text('${info['notes']}'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(d), child: const Text('لاحقًا')),
                  FilledButton(
                      onPressed: () {
                        Navigator.pop(d);
                        launchUrl(Uri.parse(appLink), mode: LaunchMode.externalApplication);
                      },
                      child: const Text('حدّث الآن')),
                ],
              ));
    } catch (_) {
      // بلا إنترنت: لا شيء
    } finally {
      c.close();
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
