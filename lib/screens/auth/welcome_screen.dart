import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // الشعار أو الأيقونة
              const Icon(
                Icons.school_rounded,
                size: 100,
                color: Color(0xFF4FA8E5),
              ),
              const SizedBox(height: 20),
              const Text(
                "EduBridge",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4FA8E5),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "بوابتك نحو المستقبل المهني\nاربط مهاراتك بفرص العمل الحقيقية",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
              ),
              const Spacer(),

              // زر تسجيل الطالب (يوجه لصفحة تسجيل الطالب)
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/signup_student');
                },
                child: const Text(
                  "تسجيل حساب طالب جديد",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 15),

              // زر تسجيل الشركة (يوجه لصفحة تسجيل الشركة)
              OutlinedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/signup_company');
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  side: const BorderSide(color: Color(0xFF4FA8E5), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "تسجيل منشأة / شركة",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4FA8E5),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // رابط تسجيل الدخول (يوجه لصفحة الدخول)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "لديك حساب بالفعل؟ ",
                    style: TextStyle(color: Colors.grey),
                  ),
                  GestureDetector(
                    onTap: () {
                      // تم التعديل هنا لربط الصفحة بمسار الدخول
                      Navigator.pushNamed(context, '/login');
                    },
                    child: const Text(
                      "سجّل الدخول",
                      style: TextStyle(
                        color: Color(0xFF4FA8E5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
