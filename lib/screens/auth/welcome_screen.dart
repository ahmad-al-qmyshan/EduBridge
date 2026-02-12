import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // الشعار البرمجي (الطربوش)
                const Icon(
                  Icons.school_rounded,
                  size: 120,
                  color: Color(0xFF4FA8E5),
                ),
                const SizedBox(height: 10),
                const Text(
                  "EduBridge",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4FA8E5),
                  ),
                ),
                const Text(
                  "جسر التواصل بين الطلاب والشركات",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 60),

                // 1. زر تسجيل الدخول (الأساسي - ممتلئ)
                ElevatedButton(
                  onPressed: () {
                    // سيتم ربط شاشة الدخول لاحقاً
                  },
                  child: const Text("تسجيل الدخول", style: TextStyle(fontSize: 18)),
                ),
                
                const SizedBox(height: 20),

                // صف الأزرار الفرعية (طالب / شركة بجانب بعض)
                Row(
                  children: [
                    // 2. إنشاء حساب طالب (مفرغ - Outlined)
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 55),
                          side: const BorderSide(color: Color(0xFF4FA8E5)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pushNamed(context, '/signup_student'),
                        child: const Text("إنشاء حساب طالب", style: TextStyle(fontSize: 14)),
                      ),
                    ),
                    const SizedBox(width: 15),
                    // 3. إنشاء حساب شركة (مفرغ - Outlined)
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 55),
                          side: const BorderSide(color: Color(0xFF4FA8E5)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          // مسار الشركات لاحقاً
                        },
                        child: const Text("إنشاء حساب شركة", style: TextStyle(fontSize: 14)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}