import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'otp_verification_screen.dart';

// =============================================================================
// GetX Controller for Instructor Signup Logic
// =============================================================================
class SignupInstructorController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final fatherNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final majorController = TextEditingController();
  final departmentController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  final RxDouble passwordStrength = 0.0.obs;
  final RxString strengthLabel = ''.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void checkPasswordStrength(String value) {
    double strength = 0.0;
    if (value.length >= 8) strength += 0.25;
    if (value.contains(RegExp(r'[A-Z]'))) strength += 0.25;
    if (value.contains(RegExp(r'[0-9]'))) strength += 0.25;
    if (value.contains(RegExp(r'[^a-zA-Z0-9]'))) strength += 0.25;

    passwordStrength.value = strength;

    if (strength < 0.5) {
      strengthLabel.value = 'strength_weak'.tr;
    } else if (strength < 1.0) {
      strengthLabel.value = 'strength_medium'.tr;
    } else {
      strengthLabel.value = 'strength_strong'.tr;
    }
  }

  Future<void> registerInstructor() async {
    if (!formKey.currentState!.validate()) return;

    final String password = passwordController.text;
    final bool hasMinLength = password.length >= 8;
    final bool hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final bool hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final bool hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final bool hasSpecialChar = RegExp(r'[^a-zA-Z0-9]').hasMatch(password);

    if (!hasMinLength || !hasUppercase || !hasLowercase || !hasNumber || !hasSpecialChar) {
      Get.snackbar('error'.tr, 'password_requirements'.tr, backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      return; 
    }

    final instructorData = {
      'id': '',
      'firstName': firstNameController.text.trim(),
      'fatherName': fatherNameController.text.trim(),
      'lastName': lastNameController.text.trim(),
      'fullName': '${firstNameController.text.trim()} ${fatherNameController.text.trim()} ${lastNameController.text.trim()}',
      'major': majorController.text.trim(),
      'department': departmentController.text.trim(),
      'phone': phoneController.text.trim(),
      'email': emailController.text.trim(),
    };

    try {
      isLoading.value = true;
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: password,
      );
      String uid = userCred.user!.uid;
      instructorData['id'] = uid;
      
      await _firestore.collection('Instructors').doc(uid).set(instructorData);
      Get.offAllNamed('/instructor_wrapper');
    } on FirebaseAuthException catch (e) {
      Get.snackbar('error'.tr, e.message ?? 'An error occurred', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('error'.tr, e.toString(), backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    firstNameController.dispose();
    fatherNameController.dispose();
    lastNameController.dispose();
    majorController.dispose();
    departmentController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

// =============================================================================
// GetX View for Instructor Signup UI
// =============================================================================
class SignupInstructorScreen extends StatelessWidget {
  const SignupInstructorScreen({super.key});

  InputDecoration _inputDecoration(String label, IconData icon, ThemeData theme) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: theme.colorScheme.primary),
      filled: true,
      fillColor: theme.brightness == Brightness.light ? const Color(0xFFF5F5F5) : const Color(0xFF2A2A2A),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SignupInstructorController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('instructor_registration'.tr),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller.firstNameController,
                        decoration: _inputDecoration('first_name'.tr, Icons.person_outline, theme),
                        validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: controller.fatherNameController,
                        decoration: _inputDecoration('father_name'.tr, Icons.person_outline, theme),
                        validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: controller.lastNameController,
                        decoration: _inputDecoration('last_name'.tr, Icons.person_outline, theme),
                        validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.majorController,
                  decoration: _inputDecoration('major'.tr, Icons.school_outlined, theme),
                  validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.departmentController,
                  decoration: _inputDecoration('department'.tr, Icons.account_balance_outlined, theme),
                  validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration('phone_number'.tr, Icons.phone_outlined, theme),
                  validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration('email'.tr, Icons.email_outlined, theme),
                  validator: (v) => (v == null || !v.contains('@')) ? 'invalid_email'.tr : null,
                ),
                const SizedBox(height: 16),
                Obx(() => TextFormField(
                      controller: controller.passwordController,
                      obscureText: controller.obscurePassword.value,
                      onChanged: controller.checkPasswordStrength,
                      decoration: _inputDecoration('password'.tr, Icons.lock_outline, theme).copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(controller.obscurePassword.value ? Icons.visibility_off : Icons.visibility),
                          onPressed: controller.togglePasswordVisibility,
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6) ? 'password_too_short'.tr : null,
                    )),
                const SizedBox(height: 32),
                Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value ? null : controller.registerInstructor,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: controller.isLoading.value
                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : Text('create_account'.tr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}