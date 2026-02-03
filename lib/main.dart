import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// ملاحظة لليدر: السطر القادم قد يظهر تحته خط أحمر مؤقتًا حتى تضغط Ctrl+S
import 'l10n/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduBridge',
      
      // إعدادات اللغات (Localization)
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar'), // العربية
        Locale('en'), // الإنجليزية
      ],
      // يمكنك تغيير 'ar' إلى 'en' لتجربة تحول لغة التطبيق بالكامل
      locale: const Locale('ar'), 

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 43, 81, 207)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // هنا نستخدم النص المترجم من ملفات الـ .arb
        title: Text(AppLocalizations.of(context)!.login),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('مرحباً بك في منصة جسر التعليم'),
      ),
    );
  }
}