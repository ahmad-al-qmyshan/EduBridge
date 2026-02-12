import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ✅ استيراد الملفات التي أنشأناها (تأكد من صحة المسارات حسب مشروعك)
import '../../models/student_model.dart';
import '../../services/auth_service.dart';
import '../student/main_wrapper.dart'; // الصفحة الرئيسية للطالب بعد التسجيل

class SignupStudentScreen extends StatefulWidget {
  const SignupStudentScreen({super.key});

  @override
  State<SignupStudentScreen> createState() => _SignupStudentScreenState();
}

class _SignupStudentScreenState extends State<SignupStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService(); // ✅ استدعاء خدمة المصادقة

  // حالة التحميل (لإظهار دائرة الانتظار)
  bool _isLoading = false;

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _fatherNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _gpaController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? selectedUniversity;
  String? selectedGpaSystem;

  final List<String> saudiUniversities = [
    'جامعة الملك سعود', 'جامعة الإمام محمد بن سعود الإسلامية', 'جامعة الملك عبدالعزيز',
    'جامعة أم القرى', 'جامعة الملك فهد للبترول والمعادن', 'جامعة الملك فيصل',
    'جامعة الملك خالد', 'جامعة القصيم', 'جامعة طيبة', 'جامعة الطائف', 'جامعة حائل',
    'جامعة جازان', 'جامعة الجوف', 'جامعة الباحة', 'جامعة تبوك', 'جامعة نجران',
    'جامعة الحدود الشمالية', 'جامعة الأميرة نورة بنت عبدالرحمن', 'جامعة الأمير سطام بن عبدالعزيز',
    'جامعة شقراء', 'جامعة المجمعة', 'جامعة جدة', 'جامعة بيشة', 'جامعة حفر الباطن', 'الجامعة السعودية الإلكترونية'
  ];

  @override
  void dispose() {
    _firstNameController.dispose();
    _fatherNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _gpaController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // دالة التسجيل الحقيقية
  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true); // بدء التحميل

    // 1. تجهيز بيانات الطالب في المودل
    StudentModel newStudent = StudentModel(
      firstName: _firstNameController.text.trim(),
      fatherName: _fatherNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      university: selectedUniversity!,
      gpaSystem: selectedGpaSystem!,
      gpa: double.parse(_gpaController.text.trim()),
      role: 'student', // تحديد الدور
    );

    // 2. إرسال البيانات للسرفيس
    String? result = await _authService.registerStudent(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      studentModel: newStudent,
    );

    setState(() => _isLoading = false); // إيقاف التحميل

    if (result == null) {
      // ✅ نجاح: الانتقال للصفحة الرئيسية
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainWrapper()), // تأكد أن لديك هذا الكلاس
        (route) => false,
      );
    } else {
      // ❌ فشل: إظهار رسالة الخطأ
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result), backgroundColor: Colors.red),
      );
    }
  }

  // تسجيل الدخول بقوقل (تحتاج تعديل لاحقاً لإنشاء مستند في فايرستور)
  Future<void> _signInWithGoogle() async {
      // ... (نفس الكود السابق للتسجيل بقوقل)
      // ملاحظة: للتسجيل الاحترافي بقوقل نحتاج خطوة إضافية لإنشاء الـ StudentModel
      // لكن سنركز الآن على الإيميل والباسورد
  }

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
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.8),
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
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF4FA8E5)), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text("حساب طالب جديد", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4FA8E5))),
              const SizedBox(height: 25),

              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: Color(0xFF4FA8E5)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.g_mobiledata, size: 35, color: Colors.red),
                label: const Text("التسجيل السريع بواسطة Google", style: TextStyle(color: Colors.black87)),
                onPressed: _signInWithGoogle,
              ),
              
              const SizedBox(height: 30),

              Row(children: [
                Expanded(child: _buildField("الاسم الأول", Icons.person_outline, _firstNameController)),
                const SizedBox(width: 8),
                Expanded(child: _buildField("الأب", Icons.person_outline, _fatherNameController)),
                const SizedBox(width: 8),
                Expanded(child: _buildField("العائلة", Icons.people_outline, _lastNameController)),
              ]),
              const SizedBox(height: 15),

              _buildField("البريد الإلكتروني", Icons.email_outlined, _emailController),
              const SizedBox(height: 15),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                decoration: _uiKitDecoration("رقم الجوال (05xxxxxxxx)", Icons.phone_android_outlined),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'مطلوب';
                  if (!val.startsWith('05')) return 'يجب أن يبدأ بـ 05';
                  if (val.length != 10) return 'يجب أن يكون 10 أرقام';
                  return null;
                },
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                isExpanded: true,
                menuMaxHeight: 300,
                decoration: _uiKitDecoration("اختر الجامعة الحكومية", Icons.school_outlined),
                dropdownColor: Colors.white,
                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF4FA8E5)),
                items: saudiUniversities.map((uni) => DropdownMenuItem(
                  value: uni, 
                  child: Text(uni, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)
                )).toList(),
                onChanged: (val) => setState(() => selectedUniversity = val),
                validator: (val) => val == null ? 'يرجى اختيار الجامعة' : null,
              ),
              const SizedBox(height: 15),

              Row(children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: _uiKitDecoration("النظام", Icons.straighten),
                    dropdownColor: Colors.white,
                    items: ['4', '5', '100'].map((sys) => DropdownMenuItem(value: sys, child: Text("من $sys"))).toList(),
                    onChanged: (val) => setState(() { selectedGpaSystem = val; _gpaController.clear(); }),
                    validator: (val) => val == null ? 'مطلوب' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _gpaController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                    decoration: _uiKitDecoration("المعدل", Icons.grade_outlined),
                    validator: (val) {
                      if (selectedGpaSystem == null) return 'حدد النظام';
                      if (val == null || val.isEmpty) return 'أدخل القيمة';
                      double maxGpa = double.parse(selectedGpaSystem!);
                      double? enteredGpa = double.tryParse(val);
                      if (enteredGpa == null) return 'رقم غير صحيح';
                      if (enteredGpa > maxGpa) return 'لا يتجاوز $maxGpa';
                      return null;
                    },
                  ),
                ),
              ]),
              const SizedBox(height: 15),

              _buildField("كلمة المرور", Icons.lock_outline, _passwordController, isPassword: true, 
                validator: (value) {
                  if (value == null || value.isEmpty) return 'مطلوب';
                  if (value.length < 6) return 'يجب أن تكون 6 خانات على الأقل'; // تبسيط التحقق للتجربة
                  return null;
                }
              ),
              const SizedBox(height: 15),
              _buildField("تأكيد كلمة المرور", Icons.lock_reset, _confirmPasswordController, isPassword: true, 
                validator: (val) {
                  if (val == null || val.isEmpty) return 'مطلوب';
                  if (val != _passwordController.text) return 'كلمة المرور غير متطابقة';
                  return null;
                }
              ),
              
              const SizedBox(height: 40),
              
              // ✅ زر التسجيل المربوط بالمنطق
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: const Color(0xFF4FA8E5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isLoading ? null : _signUp, // تعطيل الزر أثناء التحميل
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white) // إظهار مؤشر التحميل
                  : const Text("إنشاء الحساب والتميز", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, IconData icon, TextEditingController controller, {bool isPassword = false, bool isNumber = false, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: _uiKitDecoration(label, icon),
      validator: validator ?? (val) => val!.isEmpty ? 'مطلوب' : null,
    );
  }
}