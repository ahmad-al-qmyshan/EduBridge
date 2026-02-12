import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // حل مشكلة الخط الأحمر تحت Firestore
import 'package:animate_do/animate_do.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  // الألوان المعتمدة للتصميم
  static const Color primaryBlue = Color(0xFF2D50ED);
  static const Color darkNavy = Color(0xFF06112D);

  // دالة تسجيل الدخول وفحص نوع الحساب
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      // 1. المصادقة عبر Firebase Auth
      UserCredential userCred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final String uid = userCred.user!.uid;

      // 2. فحص كولكشن الطلاب أولاً
      var studentDoc = await FirebaseFirestore.instance.collection('students').doc(uid).get();

      if (studentDoc.exists) {
        if (mounted) Navigator.pushReplacementNamed(context, '/home');
      } else {
        // 3. إذا لم يوجد، فحص كولكشن الشركات
        var companyDoc = await FirebaseFirestore.instance.collection('companies').doc(uid).get();
        if (companyDoc.exists) {
          if (mounted) Navigator.pushReplacementNamed(context, '/home_company');
        } else {
          throw "نوع الحساب غير مسجل في قاعدة البيانات";
        }
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("خطأ في البريد أو كلمة المرور")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // الدائرة الزرقاء العلوية
          Positioned(
            top: -100, right: -50,
            child: FadeInDown(
              child: Container(width: 300, height: 300, decoration: const BoxDecoration(color: primaryBlue, shape: BoxShape.circle)),
            ),
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(icon: const Icon(Icons.arrow_back, color: darkNavy), onPressed: () => Navigator.pop(context)),
                  const SizedBox(height: 20),
                  const Text("تسجيل الدخول", style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: darkNavy)),
                ],
              ),
            ),
          ),

          // الحاوية السفلية الداكنة
          Align(
            alignment: Alignment.bottomCenter,
            child: FadeInUp(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.65,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                decoration: const BoxDecoration(color: darkNavy, borderRadius: BorderRadius.vertical(top: Radius.circular(50))),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("البريد الإلكتروني", style: TextStyle(color: Colors.white, fontSize: 16)),
                        const SizedBox(height: 10),
                        _buildInputField(_emailController, "اكتب هنا...", false),
                        const SizedBox(height: 25),
                        const Text("كلمة المرور", style: TextStyle(color: Colors.white, fontSize: 16)),
                        const SizedBox(height: 10),
                        _buildInputField(_passwordController, "اكتب هنا...", true),
                        const SizedBox(height: 50),
                        
                        Center(
                          child: SizedBox(
                            width: 180, height: 55,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                              child: _isLoading 
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text("دخول", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hint, bool isPassword) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      textAlign: TextAlign.right,
      style: const TextStyle(color: Colors.white),
      validator: (value) => (value == null || value.isEmpty) ? "هذا الحقل مطلوب" : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      ),
    );
  }
}