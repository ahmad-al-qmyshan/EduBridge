import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:edubridge/firebase_options.dart';

// استدعاء ملفات الشاشات
import 'package:edubridge/screens/auth/welcome_screen.dart';
import 'package:edubridge/screens/auth/signup_student_screen.dart';
import 'package:edubridge/screens/auth/signup_company_screen.dart';
import 'package:edubridge/screens/auth/login_screen.dart'; // 1. استدعاء ملف الدخول

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const EduBridgeApp());
}

class EduBridgeApp extends StatelessWidget {
  const EduBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EduBridge',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Cairo', // تأكد من إضافة الخط في pubspec.yaml إذا أردت
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4FA8E5)),
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      routes: {
        // الشاشات الأساسية
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(), // 2. مسار تسجيل الدخول
        '/signup_student': (context) => const SignupStudentScreen(),
        '/signup_company': (context) => const SignupCompanyScreen(),

        // 3. مسارات مؤقتة للصفحات الرئيسية (سنقوم ببرمجتها لاحقاً)
        // وضعتها هنا عشان لو سجلت دخول بنجاح ما يطفي التطبيق
        '/home_student': (context) => const Scaffold(
          body: Center(child: Text("أهلاً بك في صفحة الطالب")),
        ),
        '/home_company': (context) => const Scaffold(
          body: Center(child: Text("أهلاً بك في صفحة الشركة")),
        ),
      },
    );
  }
}
