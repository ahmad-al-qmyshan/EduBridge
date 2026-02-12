import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// ✅ استيراد الشاشات (تأكد أن المسارات تطابق أماكن ملفاتك)
import 'screens/auth/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_student_screen.dart'; // تأكد أنك أنشأت هذا الملف
// import 'screens/auth/signup_company_screen.dart'; // لو عندك شاشة تسجيل شركة
import 'screens/student/main_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EduBridge',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // الشاشة التي يبدأ منها التطبيق
      home: const WelcomeScreen(),

      // ✅ هذا هو الجزء الناقص الذي سبب المشكلة
      // هنا نعرف أسماء الصفحات لكي يفهمها التطبيق عند التنقل
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup_student': (context) => const SignupStudentScreen(),
        '/home': (context) => const MainWrapper(),
        // '/signup_company': (context) => const SignupCompanyScreen(),
      },
    );
  }
}