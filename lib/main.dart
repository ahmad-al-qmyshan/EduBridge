import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'screens/login_screen.dart'; // تأكد من أن هذا المسار صحيح في مشروعك

void main() async {
  // 1. التأكد من تهيئة أدوات فلاتر
  WidgetsFlutterBinding.ensureInitialized();

  // 2. الربط اليدوي المباشر باستخدام بياناتك من الصورة
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDlQtOFek-BqM2dud4rZcRaOb4dFriloYI",
      authDomain: "edubridge-64607.firebaseapp.com",
      projectId: "edubridge-64607",
      storageBucket: "edubridge-64607.firebasestorage.app",
      messagingSenderId: "297929347935",
      appId: "1:297929347935:web:74a6ef7316228d2f2f5cea",
      measurementId: "G-R4B8QNEZEK",
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduBridge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00B894)),
        useMaterial3: true,
      ),
      // تشغيل شاشة تسجيل الدخول كبداية
      home: const LoginScreen(),
    );
  }
}