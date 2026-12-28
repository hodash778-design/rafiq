import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// إشعارات التحديث: تصل والتطبيق مقفول، ويرسلها صاحب التطبيق للموضوع all
Future<void> initPush() async {
  try {
    await Firebase.initializeApp(
        options: const FirebaseOptions(
            apiKey: 'AIzaSyDhS31LS538sNbcu0c28e6zn8IuDjq3d64',
            appId: '1:645875934599:android:f3043843b0876454afdf22',
            messagingSenderId: '645875934599',
            projectId: 'rafiq-ff8e4'));
    await FirebaseMessaging.instance.requestPermission();
    await FirebaseMessaging.instance.subscribeToTopic('all');
  } catch (_) {
    // بدون خدمات جوجل أو بدون إنترنت: يعمل التطبيق كالمعتاد
  }
}
