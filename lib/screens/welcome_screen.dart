import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2D50ED);
    const Color darkNavy = Color(0xFF06112D);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // الجزء العلوي: اللوجو والاسم
          Column(
            children: [
              const SizedBox(height: 100),
              FadeInDown(
                child: Center(
                  child: Image.asset(
                    'assets/logo.png', // شعار الطربوش
                    height: 150,
                    errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.school, size: 100, color: primaryBlue),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeInDown(
                delay: const Duration(milliseconds: 500),
                child: const Text(
                  "EduBridge",
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: primaryBlue),
                ),
              ),
            ],
          ),

          // الجزء السفلي: المنحنى والخيارات الثلاثة
          Align(
            alignment: Alignment.bottomCenter,
            child: FadeInUp(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.48,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: darkNavy,
                  borderRadius: BorderRadius.vertical(top: Radius.elliptical(500, 150)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    // 1. زر تسجيل الدخول
                    _buildButton(context, "تسجيل الدخول", primaryBlue, Colors.white, '/login'),
                    
                    const SizedBox(height: 25),
                    
                    // 2. تقسيم خيارات إنشاء الحساب بالعرض
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildOutlineButton(context, "إنشاء حساب طالب", '/signup_student'),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildOutlineButton(context, "إنشاء حساب شركة", '/signup_company'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ويدجت الزر الأساسي (Login)
  Widget _buildButton(BuildContext context, String text, Color bg, Color txt, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, route),
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          minimumSize: const Size.fromHeight(55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: Text(text, style: TextStyle(color: txt, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ويدجت زر الاختيار (Student/Company)
  Widget _buildOutlineButton(BuildContext context, String text, String route) {
    return OutlinedButton(
      onPressed: () => Navigator.pushNamed(context, route),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFF2D50ED), width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
    );
  }
}