import 'firebase_options.dart'; // هذا السطر هو الحل
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // هذا الملف أساسي لتشغيل الفايربيس على الويب

// استيراد الشاشات التي قمت بإنشائها
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_student_screen.dart';
import 'screens/signup_company_screen.dart';
import 'screens/main_wrapper.dart';

void main() async {
  // التأكد من استقرار الإضافات
  WidgetsFlutterBinding.ensureInitialized();
  
  // تهيئة Firebase مع إعدادات المنصة الحالية لضمان عدم ظهور الصفحة البيضاء
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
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
        // قمنا بتعطيل الخط مؤقتاً لحل مشكلة Font manifest does not exist
        // fontFamily: 'Cairo', 
        primaryColor: const Color(0xFF2D50ED),
        useMaterial3: true,
      ),
      
      // نقطة البداية الأساسية
      initialRoute: '/', 
      
      // جدول المسارات (Routes)
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup_student': (context) => const SignupStudentScreen(),
        '/signup_company': (context) => const SignupCompanyScreen(),
        '/home': (context) => const MainWrapper(),
      },
    );
  }
}