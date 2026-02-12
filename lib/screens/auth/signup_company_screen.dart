import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:google_sign_in/google_sign_in.dart'; // تأكد من وجود المكتبة

class SignupCompanyScreen extends StatefulWidget {
  const SignupCompanyScreen({super.key});

  @override
  State<SignupCompanyScreen> createState() => _SignupCompanyScreenState();
}

class _SignupCompanyScreenState extends State<SignupCompanyScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers (وحدات التحكم بالحقول بناءً على المودل)
  final TextEditingController _nameController =
      TextEditingController(); // اسم الشركة
  final TextEditingController _crController =
      TextEditingController(); // السجل التجاري
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _mapsController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String? selectedSector; // لتخزين القطاع المختار

  // قائمة قطاعات الأعمال الشائعة
  final List<String> businessSectors = [
    'تقنية المعلومات والبرمجيات',
    'الهندسة والإنشاءات',
    'المالية والمحاسبة',
    'التسويق والإعلان',
    'التعليم والتدريب',
    'الرعاية الصحية',
    'التصنيع والإنتاج',
    'الاستشارات الإدارية',
    'أخرى',
  ];

  // دالة الديكور الموحد (نفس المستخدمة في شاشة الطالب)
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

  // دالة التسجيل (سيتم ربطها بـ Auth Service لاحقاً)
  void _submitRegistration() {
    if (_formKey.currentState!.validate()) {
      // هنا سنقوم لاحقاً بإنشاء كائن CompanyModel وإرساله للفايربيس
      /*
      final newCompany = CompanyModel(
        id: '', // سيتم تعيينه من فايربيس
        registrationNumber: _crController.text,
        name: _nameController.text,
        city: _cityController.text,
        email: _emailController.text,
        sector: selectedSector!,
        googleMapsUrl: _mapsController.text,
        websiteUrl: _websiteController.text,
        description: _descController.text,
        logoUrl: '', // يمكن رفعه لاحقاً
      );
      */
      print("✅ بيانات الشركة جاهزة للإرسال: ${_nameController.text}");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("جاري إنشاء حساب المنشأة...")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "حساب منشأة جديد",
          style: TextStyle(color: Colors.black87, fontSize: 18),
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.business_center_rounded,
                size: 60,
                color: Color(0xFF4FA8E5),
              ),
              const SizedBox(height: 10),
              const Text(
                "سجّل شركتك وابحث عن أفضل المواهب",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // --- بيانات الشركة الأساسية ---
              _buildField("اسم المنشأة", Icons.business, _nameController),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _crController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(
                          10,
                        ), // السجل التجاري عادة 10 أرقام
                      ],
                      decoration: _uiKitDecoration(
                        "السجل التجاري",
                        Icons.verified_user_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'مطلوب';
                        if (val.length < 10) return 'يجب أن يكون 10 أرقام';
                        return null;
                      },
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

              // --- القطاع (Dropdown) ---
              DropdownButtonFormField<String>(
                decoration: _uiKitDecoration(
                  "مجال/قطاع الشركة",
                  Icons.category_outlined,
                ),
                dropdownColor: Colors.white,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF4FA8E5),
                ),
                items: businessSectors
                    .map(
                      (sector) => DropdownMenuItem(
                        value: sector,
                        child: Text(
                          sector,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => selectedSector = val),
                validator: (val) => val == null ? 'يرجى اختيار القطاع' : null,
              ),
              const SizedBox(height: 15),

              // --- معلومات التواصل ---
              _buildField(
                "البريد الإلكتروني الرسمي",
                Icons.email_outlined,
                _emailController,
                validator: (val) {
                  if (val == null || !val.contains('@')) return 'بريد غير صالح';
                  return null;
                },
              ),
              const SizedBox(height: 15),

              _buildField(
                "الموقع الإلكتروني (اختياري)",
                Icons.language,
                _websiteController,
                isRequired: false,
              ),
              const SizedBox(height: 15),

              _buildField(
                "رابط خرائط جوجل (اختياري)",
                Icons.map_outlined,
                _mapsController,
                isRequired: false,
              ),
              const SizedBox(height: 15),

              // --- الوصف ---
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: _uiKitDecoration(
                  "نبذة عن الشركة",
                  Icons.description_outlined,
                ),
                validator: (val) =>
                    val!.isEmpty ? 'يرجى كتابة نبذة تعريفية' : null,
              ),
              const SizedBox(height: 15),

              // --- كلمة المرور ---
              _buildField(
                "كلمة المرور",
                Icons.lock_outline,
                _passwordController,
                isPassword: true,
                validator: (value) {
                  if (value == null || value.length < 6)
                    return 'كلمة المرور قصيرة جداً';
                  return null;
                },
              ),
              const SizedBox(height: 15),

              _buildField(
                "تأكيد كلمة المرور",
                Icons.lock_reset,
                _confirmPasswordController,
                isPassword: true,
                validator: (val) {
                  return val != _passwordController.text
                      ? 'كلمة المرور غير متطابقة'
                      : null;
                },
              ),

              const SizedBox(height: 40),

              // --- زر التسجيل ---
              ElevatedButton(
                onPressed: _submitRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FA8E5),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  "إنشاء حساب منشأة",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Widget مساعد لبناء الحقول النصية العادية
  Widget _buildField(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isPassword = false,
    bool isRequired = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      decoration: _uiKitDecoration(label, icon),
      validator:
          validator ??
          (val) {
            if (isRequired && (val == null || val.isEmpty))
              return 'هذا الحقل مطلوب';
            return null;
          },
    );
  }
}
