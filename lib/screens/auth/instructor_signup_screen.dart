import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'instructor_signup_controller.dart';
import '../../core/password_policy.dart';

class InstructorSignupScreen extends StatelessWidget {
  const InstructorSignupScreen({super.key});

  InputDecoration _uiKitDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF6D28D9), size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE9D5FF), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF6D28D9), width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorSignupController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF6D28D9)),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.person_add_alt_1_outlined, size: 80, color: Color(0xFF6D28D9)),
                const SizedBox(height: 20),
                Text(
                  'instructor_registration'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF6D28D9)),
                ),
                const SizedBox(height: 40),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller.firstNameController,
                        decoration: _uiKitDecoration('first_name'.tr, Icons.person_outline),
                        validator: (val) => (val == null || val.isEmpty) ? 'required_field'.tr : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: controller.fatherNameController,
                        decoration: _uiKitDecoration('father_name'.tr, Icons.person_outline),
                        validator: (val) => (val == null || val.isEmpty) ? 'required_field'.tr : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: controller.lastNameController,
                        decoration: _uiKitDecoration('last_name'.tr, Icons.person_outline),
                        validator: (val) => (val == null || val.isEmpty) ? 'required_field'.tr : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.majorController,
                  decoration: _uiKitDecoration('major'.tr, Icons.school_outlined),
                  validator: (val) => (val == null || val.isEmpty) ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.departmentController,
                  decoration: _uiKitDecoration('department'.tr, Icons.account_balance_outlined),
                  validator: (val) => (val == null || val.isEmpty) ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _uiKitDecoration('phone_number'.tr, Icons.phone_outlined),
                  validator: (val) => (val == null || val.isEmpty) ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _uiKitDecoration('email'.tr, Icons.email_outlined),
                  validator: (val) => (val == null || val.isEmpty) ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller.passwordController,
                  obscureText: true,
                  decoration: _uiKitDecoration('password'.tr, Icons.lock_outline).copyWith(helperText: 'password_requirements'.tr),
                  onChanged: controller.checkPasswordStrength,
                  validator: PasswordPolicy.validator,
                ),
                const SizedBox(height: 24),
                Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value ? null : controller.signUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D28D9),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 2,
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('create_account'.tr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                )),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}