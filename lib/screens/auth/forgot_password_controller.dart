import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final isLoading = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  Future<void> sendResetEmail() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      await _auth.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );
      
      Get.back(); // العودة لشاشة تسجيل الدخول بعد الإرسال
      Get.snackbar(
        'Success',
        'reset_link_sent'.tr,
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Error',
        e.message ?? 'An unexpected error occurred.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}