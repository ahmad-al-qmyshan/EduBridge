import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // مفتاح التحقق من النموذج
  final _formKey = GlobalKey<FormState>();
  
  // وحدات التحكم بالنصوص لجلب البيانات
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  // دالة التسجيل في Firebase وحفظ البيانات في Firestore
  Future<void> _handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        // 1. إنشاء الحساب في Firebase Auth
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // 2. حفظ بيانات الطالب في مجموعة "students" في Firestore
        await FirebaseFirestore.instance
            .collection('students')
            .doc(userCredential.user!.uid)
            .set({
          'firstName': _firstNameController.text.trim(),
          'fatherName': _fatherNameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'email': _emailController.text.trim(),
          'role': 'student',
          'createdAt': FieldValue.serverTimestamp(),
        });

        // الانتقال للرئيسية بعد النجاح
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } on FirebaseAuthException catch (e) {
        String message = "حدث خطأ أثناء التسجيل";
        if (e.code == 'email-already-in-use') message = "البريد الإلكتروني مستخدم بالفعل";
        if (e.code == 'weak-password') message = "كلمة المرور ضعيفة جداً";
        
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
            // المنحنى العلوي
            Positioned(
              top: -100,
              right: -50,
              child: FadeInRight(
                child: CircleAvatar(radius: 160, backgroundColor: darkNavy),
              ),
            ),
            // زر الرجوع
            Positioned(
              top: 50,
              left: 20,
              child: FadeInLeft(
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: darkNavy, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 150),
                    FadeInLeft(
                      child: const Text(
                        "إنشاء\nحساب",
                        style: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: darkNavy, height: 1.2),
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    // الحقول مع التحقق (Validation)
                    _buildTextField(_firstNameController, "الاسم الأول", Icons.person_outline, (val) => val!.isEmpty ? "مطلوب" : null),
                    const SizedBox(height: 15),
                    _buildTextField(_fatherNameController, "اسم الأب", Icons.person_add_alt, (val) => val!.isEmpty ? "مطلوب" : null),
                    const SizedBox(height: 15),
                    _buildTextField(_lastNameController, "اسم العائلة", Icons.people_outline, (val) => val!.isEmpty ? "مطلوب" : null),
                    const SizedBox(height: 15),
                    _buildTextField(_emailController, "البريد الإلكتروني", Icons.email_outlined, (val) {
                      if (val == null || !val.contains('@')) return "أدخل بريداً صحيحاً";
                      return null;
                    }),
                    const SizedBox(height: 15),
                    _buildTextField(_passwordController, "كلمة المرور", Icons.lock_outline, (val) {
                      if (val == null || val.length < 8) return "يجب أن تكون 8 خانات على الأقل";
                      return null;
                    }, isPass: true),

                    const SizedBox(height: 40),
                    
                    // زر التسجيل مع مؤشر التحميل
                    FadeInUp(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleSignUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          minimumSize: const Size.fromHeight(60),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("إنشاء حساب", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, String? Function(String?)? validator, {bool isPass = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isPass,
      textAlign: TextAlign.right,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xFF2D50ED)),
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        errorStyle: const TextStyle(height: 0.8),
      ),
    );
  }
}