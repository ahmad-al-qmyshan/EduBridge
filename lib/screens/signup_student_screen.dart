import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupStudentScreen extends StatefulWidget {
  const SignupStudentScreen({super.key});

  @override
  State<SignupStudentScreen> createState() => _SignupStudentScreenState();
}

class _SignupStudentScreenState extends State<SignupStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _fatherName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _isLoading = false;

  Future<void> _registerStudent() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        UserCredential user = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text.trim(),
        );

        await FirebaseFirestore.instance.collection('students').doc(user.user!.uid).set({
          'firstName': _firstName.text.trim(),
          'fatherName': _fatherName.text.trim(),
          'lastName': _lastName.text.trim(),
          'email': _email.text.trim(),
          'role': 'student',
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) Navigator.pushReplacementNamed(context, '/home');
      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "حدث خطأ")));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2D50ED);
    const Color darkNavy = Color(0xFF1D2747);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Positioned(top: -100, right: -50, child: FadeInRight(child: CircleAvatar(radius: 160, backgroundColor: darkNavy))),
            Positioned(top: 50, left: 20, child: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: darkNavy), onPressed: () => Navigator.pop(context))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 150),
                    FadeInLeft(child: const Text("حساب\nطالب", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: darkNavy, height: 1.2))),
                    const SizedBox(height: 30),
                    _buildField(_firstName, "الاسم الأول", Icons.person_outline),
                    const SizedBox(height: 15),
                    _buildField(_fatherName, "اسم الأب", Icons.person_add_alt),
                    const SizedBox(height: 15),
                    _buildField(_lastName, "اسم العائلة", Icons.people_outline),
                    const SizedBox(height: 15),
                    _buildField(_email, "البريد الإلكتروني", Icons.email_outlined, isEmail: true),
                    const SizedBox(height: 15),
                    _buildField(_password, "كلمة المرور", Icons.lock_outline, isPass: true),
                    const SizedBox(height: 40),
                    FadeInUp(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _registerStudent,
                        style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, minimumSize: const Size.fromHeight(60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("إنشاء حساب طالب", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String hint, IconData icon, {bool isPass = false, bool isEmail = false}) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass,
      textAlign: TextAlign.right,
      validator: (val) => val!.isEmpty ? "هذا الحقل مطلوب" : null,
      decoration: InputDecoration(prefixIcon: Icon(icon, color: const Color(0xFF2D50ED)), hintText: hint, filled: true, fillColor: const Color(0xFFF5F5F5), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
    );
  }
}