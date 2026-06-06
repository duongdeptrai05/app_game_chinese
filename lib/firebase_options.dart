// Chạy `flutterfire configure` để tạo file này với cấu hình project Firebase thật.
// File placeholder cho phép build; thay bằng config từ Firebase Console.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError('DefaultFirebaseOptions chưa được cấu hình cho nền tảng này.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAU0L9G9UzHLK6qnXlv1A282SvdnSE_WQI',
    appId: '1:42654012416:web:a7d28513b83ab9de5ef4e5',
    messagingSenderId: '42654012416',
    projectId: 'chinese-dba48',
    authDomain: 'chinese-dba48.firebaseapp.com',
    databaseURL: 'https://chinese-dba48-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'chinese-dba48.firebasestorage.app',
    measurementId: 'G-BRHGYT18X6',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAyvqXRJlCOF1y4e6cPVS2Pacv-APaGWdI',
    appId: '1:42654012416:android:495c0c881e2185095ef4e5',
    messagingSenderId: '42654012416',
    projectId: 'chinese-dba48',
    databaseURL: 'https://chinese-dba48-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'chinese-dba48.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCZVT_R0ROG0qn9xXEI-B9xLD9VYCfpTEc',
    appId: '1:42654012416:ios:6cfa6fcfd3e3ef865ef4e5',
    messagingSenderId: '42654012416',
    projectId: 'chinese-dba48',
    databaseURL: 'https://chinese-dba48-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'chinese-dba48.firebasestorage.app',
    iosBundleId: 'com.example.appGameChinese',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCZVT_R0ROG0qn9xXEI-B9xLD9VYCfpTEc',
    appId: '1:42654012416:ios:6cfa6fcfd3e3ef865ef4e5',
    messagingSenderId: '42654012416',
    projectId: 'chinese-dba48',
    databaseURL: 'https://chinese-dba48-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'chinese-dba48.firebasestorage.app',
    iosBundleId: 'com.example.appGameChinese',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAU0L9G9UzHLK6qnXlv1A282SvdnSE_WQI',
    appId: '1:42654012416:web:d343a0bbfafe96f85ef4e5',
    messagingSenderId: '42654012416',
    projectId: 'chinese-dba48',
    authDomain: 'chinese-dba48.firebaseapp.com',
    databaseURL: 'https://chinese-dba48-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'chinese-dba48.firebasestorage.app',
    measurementId: 'G-RD779JXR09',
  );
}
