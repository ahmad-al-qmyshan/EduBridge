import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  // دالة التصميم الموحدة (نفس المستخدمة في شاشات التسجيل)
  InputDecoration _uiKitDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF4FA8E5), size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD1E9FF), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4FA8E5), width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
    );
  }

  // --- منطق تسجيل الدخول الذكي ---
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. المصادقة (Authentication)
      UserCredential userCred = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      final String uid = userCred.user!.uid;

      // 2. التوجيه الذكي (فحص نوع المستخدم)
      // أ) هل هو طالب؟
      var studentDoc = await FirebaseFirestore.instance.collection('Students').doc(uid).get();
      if (!studentDoc.exists) {
        studentDoc = await FirebaseFirestore.instance.collection('StudentModel').doc(uid).get();
      }
      if (!studentDoc.exists) {
        studentDoc = await FirebaseFirestore.instance.collection('students').doc(uid).get();
      }

      if (studentDoc.exists) {
        Get.offAllNamed('/home_student');
        return;
      }

      // ب) هل هي شركة؟
      var companyDoc = await FirebaseFirestore.instance.collection('Companies').doc(uid).get();
      if (!companyDoc.exists) {
        companyDoc = await FirebaseFirestore.instance.collection('CompanyModel').doc(uid).get();
      }
      if (!companyDoc.exists) {
        companyDoc = await FirebaseFirestore.instance.collection('companies').doc(uid).get();
      }

      if (companyDoc.exists) {
        Get.offAllNamed('/company_wrapper');
        return;
      }

      // ج) هل هو مشرف أكاديمي؟
      var instructorDoc = await FirebaseFirestore.instance.collection('Instructors').doc(uid).get();
      if (!instructorDoc.exists) {
        instructorDoc = await FirebaseFirestore.instance.collection('InstructorModel').doc(uid).get();
      }
      if (instructorDoc.exists) {
        Get.offAllNamed('/instructor_wrapper');
        return;
      }

      // د) الحساب موجود في Auth لكن غير موجود في Firestore
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("لم يتم العثور على بيانات الحساب في قاعدة البيانات."), backgroundColor: Colors.red),
        );
      }
      return;
    } on FirebaseAuthException catch (e) {
      String message = "حدث خطأ غير متوقع";
      if (e.code == 'user-not-found')
        message = "لا يوجد حساب بهذا البريد";
      else if (e.code == 'wrong-password')
        message = "كلمة المرور غير صحيحة";
      else if (e.code == 'invalid-email')
        message = "صيغة البريد الإلكتروني خاطئة";

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4FA8E5)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                // أيقونة كبيرة تعبر عن الدخول
                const Icon(
                  Icons.lock_person_outlined,
                  size: 80,
                  color: Color(0xFF4FA8E5),
                ),
                const SizedBox(height: 20),

                const Text(
                  "أهلاً بعودتك!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4FA8E5),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "سجّل دخولك للمتابعة",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 40),

                // حقل البريد
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _uiKitDecoration(
                    "البريد الإلكتروني",
                    Icons.email_outlined,
                  ),
                  validator: (val) =>
                      (val == null || val.isEmpty) ? "مطلوب" : null,
                ),
                const SizedBox(height: 20),

                // حقل كلمة المرور
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: _uiKitDecoration(
                    "كلمة المرور",
                    Icons.lock_outline,
                  ),
                  validator: (val) =>
                      (val == null || val.isEmpty) ? "مطلوب" : null,
                ),

                // زر نسيت كلمة المرور
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () {
                      // يمكن إضافة شاشة استعادة كلمة المرور لاحقاً
                    },
                    child: const Text(
                      "نسيت كلمة المرور؟",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // زر الدخول
                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4FA8E5),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "تسجيل الدخول",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),

                const SizedBox(height: 20),

                // رابط التسجيل الجديد
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "ليس لديك حساب؟ ",
                      style: TextStyle(color: Colors.grey),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/',
                      ), // العودة لشاشة الترحيب
                      child: const Text(
                        "أنشئ حساباً",
                        style: TextStyle(
                          color: Color(0xFF4FA8E5),
                          fontWeight: FontWeight.bold,
                        ),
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
