import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/auth/app_theme.dart';
import 'screens/auth/welcome_screen.dart';
import 'app_translations.dart'; 
import 'screens/auth/login_view.dart';
import 'screens/student/main_wrapper.dart';
import 'screens/company/home_company_screen.dart';
import 'screens/instructor/home_instructor_screen.dart';
import 'screens/company/main_wrapper_company.dart';
import 'screens/company/company_applications_screen.dart';
import 'package:edubridge/instructor_main_wrapper.dart';
import 'controllers/settings_controller.dart';

// 1. السطر الجديد المهم جداً لاستدعاء إعدادات الفايربيس
import 'firebase_options.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. التعديل السحري الذي سيحل مشكلة الشاشة البيضاء على الويب (Chrome)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); 

  // Make the SettingsController available globally and permanently
  Get.put(SettingsController(), permanent: true);

  runApp(const EduBridgeApp());
}

class EduBridgeApp extends StatelessWidget {
  const EduBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EduBridge',
      debugShowCheckedModeBanner: false,
      
      // --- إعدادات اللغات الجديدة ---
      translations: AppTranslations(), // الكلاس الذي يحتوي على الترجمات
      locale: Get.deviceLocale, // أخذ لغة الجهاز كافتراضية
      fallbackLocale: const Locale('en', 'US'), // لغة بديلة في حال حدث خطأ
      // -----------------------------

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // الثيم الافتراضي
      
      initialRoute: '/welcome',
      getPages: [
        GetPage(name: '/welcome', page: () => const WelcomeScreen()),
        GetPage(name: '/login', page: () => const LoginView()),
        GetPage(name: '/home_student', page: () => const MainWrapper()),
        GetPage(name: '/home_company', page: () => const HomeCompanyScreen()),
        GetPage(name: '/home_instructor', page: () => const HomeInstructorScreen()),
        GetPage(name: '/company_wrapper', page: () => const MainWrapperCompany()),
        GetPage(name: '/company_applications', page: () => const CompanyApplicationsScreen()),
        GetPage(name: '/instructor_wrapper', page: () => const InstructorMainWrapper()),
      ],
    );
  }
}