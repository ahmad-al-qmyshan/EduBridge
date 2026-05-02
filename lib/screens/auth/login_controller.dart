import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum UserRole { student, company, instructor }

class LoginController extends GetxController {
  // Instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Text Editing Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Reactive State Variables
  final isLoading = false.obs;
  final selectedRole = UserRole.student.obs;
  final obscurePassword = true.obs;

  // Method to toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  // Method to change user role
  void selectRole(UserRole role) {
    selectedRole.value = role;
  }

  // --- Core Login Logic ---
  Future<void> loginUser() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'required_field'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      // 1. Authenticate with Firebase Auth
      final UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final User? user = userCredential.user;

      if (user != null) {
        // 2. CRITICAL: Verify user role in Firestore
        String collectionName;
        switch (selectedRole.value) {
          case UserRole.student:
            collectionName = 'StudentModel';
            break;
          case UserRole.company:
            collectionName = 'Companies';
            break;
          case UserRole.instructor:
            collectionName = 'Instructors';
            break;
        }
        
        final doc = await _firestore.collection(collectionName).doc(user.uid).get();

        if (doc.exists) {
          // Role verified, navigate to the correct dashboard
          Get.offAllNamed(selectedRole.value == UserRole.student
              ? '/home_student'
              : selectedRole.value == UserRole.company ? '/company_wrapper' : '/instructor_wrapper');
        } else {
          // Role mismatch, sign out and show error
          await _auth.signOut();
          Get.snackbar(
            'login_failed'.tr,
            'invalid_role_selected'.tr, // "Invalid role selected for this account"
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      String message = 'unexpected_error'.tr;
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        message = 'invalid_credentials'.tr;
      } else if (e.code == 'invalid-email') {
        message = 'invalid_email'.tr;
      }
      Get.snackbar('login_failed'.tr, message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('error'.tr, e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}