import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupCompanyScreen extends StatefulWidget {
  const SignupCompanyScreen({super.key});

  @override
  State<SignupCompanyScreen> createState() => _SignupCompanyScreenState();
}

class _SignupCompanyScreenState extends State<SignupCompanyScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _crController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _mapsController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String? selectedSector;

  final List<String> businessSectors = [
    'تقنية المعلومات والبرمجيات',
    'الهندسة والإنشاءات',
    'المالية والمحاسبة',
    'التسويق والإعلان',
    'التعليم والتدريب',
    'الرعاية الصحية',
    'التصنيع',
    'أخرى',
  ];

  // دالة تسجيل الشركة
  Future<void> _registerCompany() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      // 1. إنشاء الحساب
      UserCredential userCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      // 2. حفظ البيانات
      await FirebaseFirestore.instance
          .collection('companies')
          .doc(userCred.user!.uid)
          .set({
            'uid': userCred.user!.uid,
            'name': _nameController.text.trim(),
            'registrationNumber': _crController.text.trim(),
            'city': _cityController.text.trim(),
            'email': _emailController.text.trim(),
            'sector': selectedSector,
            'website': _websiteController.text.trim(),
            'googleMaps': _mapsController.text.trim(),
            'description': _descController.text.trim(),
            'role': 'company', // لتمييز نوع الحساب
            'createdAt': FieldValue.serverTimestamp(),
          });

      // 3. تسجيل الخروج
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("تم تسجيل المنشأة بنجاح! يرجى تسجيل الدخول."),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "حدث خطأ"),
          backgroundColor: Colors.red,
        ),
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
        title: const Text(
          "حساب منشأة جديد",
          style: TextStyle(color: Colors.black, fontSize: 18),
        ),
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
              _buildField("اسم المنشأة", Icons.business, _nameController),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildField(
                      "السجل التجاري",
                      Icons.verified_user,
                      _crController,
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: _buildField(
                      "المدينة",
                      Icons.location_city,
                      _cityController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                decoration: _uiKitDecoration("القطاع", Icons.category),
                dropdownColor: Colors.white,
                items: businessSectors
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) => setState(() => selectedSector = val),
              ),
              const SizedBox(height: 15),
              _buildField(
                "البريد الإلكتروني",
                Icons.email_outlined,
                _emailController,
              ),
              const SizedBox(height: 15),
              _buildField(
                "كلمة المرور",
                Icons.lock_outline,
                _passwordController,
                isPassword: true,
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
                onPressed: _isLoading ? null : _registerCompany,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("إنشاء حساب منشأة"),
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
    bool isNumber = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: _uiKitDecoration(label, icon),
      validator: validator ?? (val) => val!.isEmpty ? 'مطلوب' : null,
    );
  }
}
