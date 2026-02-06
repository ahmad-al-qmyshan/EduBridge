import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // تعريف الـ Controllers لاستلام البيانات من المستخدم
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signUp() async {
    // 1. التحقق من البيانات قبل الإرسال
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("الرجاء ملء كافة الحقول")),
      );
      return;
    }
    
    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("كلمة المرور يجب أن لا تقل عن 6 خانات")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. أمر إنشاء الحساب في Firebase
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // إذا نجح، نعود لصفحة تسجيل الدخول
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("تم إنشاء الحساب بنجاح! يمكنك الآن تسجيل الدخول")),
        );
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      // 3. معالجة أخطاء الويب (TypeError) التي واجهتها سابقاً
      String message = "حدث خطأ في التسجيل";
      if (e.code == 'email-already-in-use') message = "هذا البريد مستخدم بالفعل";
      else if (e.code == 'weak-password') message = "كلمة المرور ضعيفة جداً";
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("حدث خطأ غير متوقع")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إنشاء حساب جديد", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF00B894),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.person_add_alt_1_rounded, size: 80, color: Color(0xFF00B894)),
            const SizedBox(height: 40),
            
            // حقول الإدخال
            _buildTextField(_nameController, "الاسم الكامل", Icons.person_outline),
            const SizedBox(height: 20),
            _buildTextField(_emailController, "البريد الإلكتروني", Icons.email_outlined),
            const SizedBox(height: 20),
            _buildTextField(_passwordController, "كلمة المرور", Icons.lock_outline, isPassword: true),
            
            const SizedBox(height: 40),
            
            _isLoading 
              ? const CircularProgressIndicator(color: Color(0xFF00B894))
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00B894),
                    minimumSize: const Size.fromHeight(55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: _signUp,
                  child: const Text("إنشاء الحساب", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF00B894)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}