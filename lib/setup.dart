import 'lang.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'main.dart';

/// مرة واحدة: إلغاء قيود البطارية حتى لا يتوقف الأذان والتنبيهات
Future<void> askBattery(BuildContext context) async {
  if (prefs.getBool('batteryAsked') ?? false) return;
  await prefs.setBool('batteryAsked', true);
  if (!context.mounted) return;
  await showDialog(
      context: context,
      builder: (d) => AlertDialog(
            title: Text(tl('ليصلك الأذان في وقته')),
            content: Text(tl('اسمح للتطبيق بالعمل دون قيود البطارية. وفي بعض الموبايلات فعّل أيضًا «التشغيل التلقائي» من إعدادات التطبيق.')),
            actions: [
              TextButton(onPressed: openAppSettings, child: Text(tl('إعدادات التطبيق'))),
              FilledButton(
                  onPressed: () async {
                    await Permission.ignoreBatteryOptimizations.request();
                    if (d.mounted) Navigator.pop(d);
                  },
                  child: Text(tl('سماح'))),
            ],
          ));
}
