// تم إنشاء هذا الملف يدوياً باستخدام إعدادات Firebase لمتصفح الويب (JavaScript Config)

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
// ⭐️ تم إضافة kIsWeb إلى الاستيراد ⭐️
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, kIsWeb; 

// 🛑 بياناتك الحقيقية التي استخرجناها من ملف firebase.js 🛑
const String webApiKey = 'AIzaSyAA2JbmtD52JMCz483glEV8eX1ZDeK0fZE';
const String webAppId = '1:32660558108:web:102632793b65058953ead9';
const String webMessagingSenderId = '32660558108';
const String webProjectId = 'aksabeg-b6571';
const String webStorageBucket = 'aksabeg-b6571.appspot.com';
// -------------------------------------------------------------------

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // ⭐️ التصحيح: نستخدم kIsWeb للتحقق من منصة الويب ⭐️
    if (kIsWeb) {
      return web;
    } 
    
    // نستخدم الـ switch للتعامل مع المنصات Native الأخرى، والتي لا تزال غير مدعومة في إعداداتنا
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      default:
        // إرجاع خطأ إذا حاولنا البناء على منصة Native بدون إعدادات كاملة
        throw UnsupportedError(
          'DefaultFirebaseOptions are only supported for web in this configuration.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: webApiKey,
    appId: webAppId,
    messagingSenderId: webMessagingSenderId,
    projectId: webProjectId,
    storageBucket: webStorageBucket,
    authDomain: 'aksabeg-b6571.firebaseapp.com',
  );
}
