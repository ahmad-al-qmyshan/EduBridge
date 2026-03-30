import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// =============================================================================
// GetX Controller for Instructor Signup Logic
// =============================================================================
class SignupInstructorController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final universityController = TextEditingController();
  final academicIdController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> registerInstructor() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final String uid = userCredential.user!.uid;

      // Save to the new 'Instructors' collection
      await _firestore.collection('Instructors').doc(uid).set({
        'id': uid,
        'name': nameController.text.trim(),
        'university': universityController.text.trim(),
        'academicId': academicIdController.text.trim(),
        'email': emailController.text.trim(),
      });

      Get.snackbar(
        "Success",
        "Instructor account created successfully!",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.offAllNamed('/home_instructor'); // Assumes a future instructor home screen

    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        "Registration Failed",
        e.message ?? "An error occurred.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    universityController.dispose();
    academicIdController.dispose();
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
                TextFormField(
                  controller: controller.nameController,
                  decoration: _inputDecoration('full_name'.tr, Icons.person_outline, theme),
                  validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.universityController,
                  decoration: _inputDecoration('university_faculty'.tr, Icons.school_outlined, theme),
                  validator: (v) => v!.isEmpty ? 'required_field'.tr : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.academicIdController,
                  decoration: _inputDecoration('academic_id'.tr, Icons.badge_outlined, theme),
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