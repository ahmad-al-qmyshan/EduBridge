import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/firestore_collections.dart';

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
    if (emailController.text.trim().isEmpty || passwordController.text.isEmpty) {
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
        password: passwordController.text,
      );

      final User? user = userCredential.user;

      if (user != null) {
        // Verify the selected role, checking the canonical collection
        // first and legacy collections for backwards compatibility.
        final collections = switch (selectedRole.value) {
          UserRole.student => FirestoreCollections.studentProfiles,
          UserRole.company => FirestoreCollections.companyProfiles,
          UserRole.instructor => FirestoreCollections.instructorProfiles,
        };
        final doc = await FirestoreCollections.firstExistingProfile(
          _firestore,
          collections,
          user.uid,
        );

        if (doc != null) {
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
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'invalid_credentials'.tr;
      } else if (e.code == 'invalid-email') {
        message = 'invalid_email'.tr;
      } else if (e.code == 'user-disabled' ||
          e.code == 'too-many-requests' ||
          e.code == 'network-request-failed') {
        message = 'unexpected_error'.tr;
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