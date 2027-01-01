import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/password_policy.dart';

// =============================================================================
// GetX Controller for Company Signup Logic
// =============================================================================
class SignupCompanyController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final registrationNumberController = TextEditingController();
  final cityController = TextEditingController();
  final sectorController = TextEditingController();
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
    final strength = PasswordPolicy.strength(value);
    passwordStrength.value = strength;
    strengthLabel.value = strength < 0.6
        ? 'strength_weak'.tr
        : strength < 1.0
            ? 'strength_medium'.tr
            : 'strength_strong'.tr;
  }

  Future<void> registerCompany() async {
    if (!formKey.currentState!.validate()) return;
    
    final String password = passwordController.text;
    if (!PasswordPolicy.isValid(password)) {
      Get.snackbar('error'.tr, 'password_requirements'.tr, backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final companyData = {
      'id': '',
      'registrationNumber': registrationNumberController.text.trim(),
      'name': nameController.text.trim(),
      'companyName': nameController.text.trim(),
      'city': cityController.text.trim(),
      'email': emailController.text.trim(),
      'sector': sectorController.text.trim(),
      'description': '',
      'websiteUrl': '',
      'googleMapsUrl': '',
      'isActive': true,
    };

    try {
      isLoading.value = true;
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: password,
      );
      String uid = userCred.user!.uid;
      companyData['id'] = uid;
      
      await _firestore.collection('Companies').doc(uid).set(companyData);
      Get.offAllNamed('/company_wrapper');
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
    nameController.dispose();
    registrationNumberController.dispose();
    cityController.dispose();
    sectorController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

// =============================================================================
// GetX View for Company Signup UI
// =============================================================================
class SignupCompanyScreen extends StatelessWidget {
  const SignupCompanyScreen({super.key});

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
    final controller = Get.put(SignupCompanyController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('company_registration'.tr),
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
                // Company Name
                TextFormField(
                  controller: controller.nameController,
                  decoration: _inputDecoration('company_name'.tr, Icons.business_outlined, theme),
                  validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 16),

                // Registration Number
                TextFormField(
                  controller: controller.registrationNumberController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('registration_number'.tr, Icons.numbers_outlined, theme),
                  validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 16),

                // City & Sector Row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller.cityController,
                        decoration: _inputDecoration('city'.tr, Icons.location_city_outlined, theme),
                        validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: controller.sectorController,
                        decoration: _inputDecoration('sector'.tr, Icons.category_outlined, theme),
                        validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration('email'.tr, Icons.email_outlined, theme),
                  validator: (v) => (v == null || !v.contains('@')) ? 'invalid_email'.tr : null,
                ),
                const SizedBox(height: 16),

                // Password
                Obx(() => TextFormField(
                  controller: controller.passwordController,
                  obscureText: controller.obscurePassword.value,
                  onChanged: controller.checkPasswordStrength,
                  decoration: _inputDecoration('password'.tr, Icons.lock_outline, theme).copyWith(
                        helperText: 'password_requirements'.tr,
                    suffixIcon: IconButton(
                      icon: Icon(controller.obscurePassword.value ? Icons.visibility_off : Icons.visibility),
                      onPressed: controller.togglePasswordVisibility,
                    ),
                  ),
                  validator: PasswordPolicy.validator,
                )),
                const SizedBox(height: 32),

                // Submit Button
                Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value ? null : controller.registerCompany,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 24, width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text('create_company_account'.tr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
