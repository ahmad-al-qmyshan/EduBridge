import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupStudentScreen extends StatefulWidget {
  const SignupStudentScreen({super.key});

  @override
  State<SignupStudentScreen> createState() => _SignupStudentScreenState();
}

class _SignupStudentScreenState extends State<SignupStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _gpaController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String? selectedUniversity;
  String? selectedGpaSystem;

  final List<String> saudiUniversities = [
    'جامعة الملك سعود',
    'جامعة الإمام محمد بن سعود الإسلامية',
    'جامعة الملك عبدالعزيز',
    'جامعة أم القرى',
    'جامعة الملك فهد للبترول والمعادن',
    'جامعة الملك فيصل',
    'جامعة الملك خالد',
    'جامعة القصيم',
    'جامعة طيبة',
    'جامعة الطائف',
    'جامعة حائل',
    'جامعة جازان',
    'جامعة الجوف',
    'جامعة الباحة',
    'جامعة تبوك',
    'جامعة نجران',
    'جامعة الحدود الشمالية',
    'جامعة الأميرة نورة بنت عبدالرحمن',
    'الجامعة السعودية الإلكترونية',
  ];

  // دالة التسجيل
  Future<void> _registerStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. إنشاء الحساب
      UserCredential userCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      // 2. حفظ البيانات في Firestore
      await FirebaseFirestore.instance
          .collection('students')
          .doc(userCred.user!.uid)
          .set({
            'uid': userCred.user!.uid,
            'firstName': _firstNameController.text.trim(),
            'fatherName': _fatherNameController.text.trim(),
            'lastName': _lastNameController.text.trim(),
            'email': _emailController.text.trim(),
            'phone': _phoneController.text.trim(),
            'university': selectedUniversity,
            'gpaSystem': selectedGpaSystem,
            'gpa': double.parse(_gpaController.text.trim()),
            'role': 'student', // لتمييز نوع الحساب
            'createdAt': FieldValue.serverTimestamp(),
          });

      // 3. تسجيل الخروج فوراً لضمان الأمان
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        // إظهار رسالة نجاح
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("تم إنشاء الحساب بنجاح! يرجى تسجيل الدخول."),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // التوجيه لصفحة الدخول
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      String msg = "حدث خطأ";
      if (e.code == 'email-already-in-use')
        msg = "البريد الإلكتروني مسجل مسبقاً";
      if (e.code == 'weak-password') msg = "كلمة المرور ضعيفة";
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("حدث خطأ: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _uiKitDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF4FA8E5), size: 20),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD1E9FF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4FA8E5)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                "حساب طالب جديد",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4FA8E5),
                ),
              ),
              const SizedBox(height: 25),

              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      "الاسم الأول",
                      Icons.person,
                      _firstNameController,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildField(
                      "الأب",
                      Icons.person,
                      _fatherNameController,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildField(
                      "العائلة",
                      Icons.people,
                      _lastNameController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              _buildField(
                "البريد الإلكتروني",
                Icons.email_outlined,
                _emailController,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: _uiKitDecoration(
                  "رقم الجوال (05xxxxxxxx)",
                  Icons.phone_android,
                ),
                validator: (val) =>
                    (val != null && val.startsWith('05') && val.length == 10)
                    ? null
                    : 'رقم غير صحيح',
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                decoration: _uiKitDecoration("الجامعة", Icons.school_outlined),
                dropdownColor: Colors.white,
                items: saudiUniversities
                    .map(
                      (u) => DropdownMenuItem(
                        value: u,
                        child: Text(u, style: const TextStyle(fontSize: 12)),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => selectedUniversity = val),
                validator: (val) => val == null ? 'مطلوب' : null,
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      decoration: _uiKitDecoration("النظام", Icons.straighten),
                      dropdownColor: Colors.white,
                      items: ['4', '5', '100']
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setState(() => selectedGpaSystem = val),
                      validator: (val) => val == null ? '!' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _gpaController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _uiKitDecoration("المعدل", Icons.grade),
                      validator: (val) => (val!.isEmpty) ? 'مطلوب' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              _buildField(
                "كلمة المرور",
                Icons.lock_outline,
                _passwordController,
                isPassword: true,
                validator: (val) => val!.length < 6 ? 'قصيرة جداً' : null,
              ),
              const SizedBox(height: 15),
              _buildField(
                "تأكيد كلمة المرور",
                Icons.lock_reset,
                _confirmPasswordController,
                isPassword: true,
                validator: (val) =>
                    val != _passwordController.text ? 'غير متطابقة' : null,
              ),

              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _isLoading ? null : _registerStudent,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("إنشاء الحساب"),
              ),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "لديك حساب بالفعل؟ ",
                    style: TextStyle(color: Colors.grey),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/login'),
                    child: const Text(
                      "تسجيل الدخول",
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

  Widget _buildField(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      decoration: _uiKitDecoration(label, icon),
      validator: validator ?? (val) => val!.isEmpty ? 'مطلوب' : null,
    );
  }
}
