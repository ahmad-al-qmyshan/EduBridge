import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupCompanyScreen extends StatefulWidget {
  const SignupCompanyScreen({super.key});

  @override
  State<SignupCompanyScreen> createState() => _SignupCompanyScreenState();
}

class _SignupCompanyScreenState extends State<SignupCompanyScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _companyName = TextEditingController();
  final TextEditingController _crNumber = TextEditingController(); // السجل التجاري
  final TextEditingController _location = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _isLoading = false;

  Future<void> _registerCompany() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        UserCredential user = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text.trim(),
        );

        await FirebaseFirestore.instance.collection('companies').doc(user.user!.uid).set({
          'companyName': _companyName.text.trim(),
          'crNumber': _crNumber.text.trim(),
          'location': _location.text.trim(),
          'email': _email.text.trim(),
          'role': 'company',
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) Navigator.pushReplacementNamed(context, '/home_company');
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
                    FadeInLeft(child: const Text("حساب\nشركة", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: darkNavy, height: 1.2))),
                    const SizedBox(height: 30),
                    _buildField(_companyName, "اسم الشركة", Icons.business_outlined),
                    const SizedBox(height: 15),
                    _buildField(_crNumber, "رقم السجل التجاري", Icons.numbers_outlined),
                    const SizedBox(height: 15),
                    _buildField(_location, "مقر الشركة (المدينة)", Icons.location_on_outlined),
                    const SizedBox(height: 15),
                    _buildField(_email, "البريد الإلكتروني الرسمي", Icons.email_outlined),
                    const SizedBox(height: 15),
                    _buildField(_password, "كلمة المرور", Icons.lock_outline, isPass: true),
                    const SizedBox(height: 40),
                    FadeInUp(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _registerCompany,
                        style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, minimumSize: const Size.fromHeight(60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                        child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("إنشاء حساب شركة", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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

  Widget _buildField(TextEditingController ctrl, String hint, IconData icon, {bool isPass = false}) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass,
      textAlign: TextAlign.right,
      validator: (val) => val!.isEmpty ? "هذا الحقل مطلوب" : null,
      decoration: InputDecoration(prefixIcon: Icon(icon, color: const Color(0xFF2D50ED)), hintText: hint, filled: true, fillColor: const Color(0xFFF5F5F5), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
    );
  }
}