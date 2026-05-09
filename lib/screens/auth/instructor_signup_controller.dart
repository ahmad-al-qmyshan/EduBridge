import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/instructor_model.dart';
import 'otp_verification_screen.dart';

class InstructorSignupController extends GetxController {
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

  final RxDouble passwordStrength = 0.0.obs;
  final RxString strengthLabel = ''.obs;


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

  Future<void> signUp() async {
    if (!formKey.currentState!.validate()) return;

    // Step 2: Strictly validate the password against the strong RegEx
    final String password = passwordController.text;
    final bool hasMinLength = password.length >= 8;
    final bool hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final bool hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final bool hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final bool hasSpecialChar = RegExp(r'[^a-zA-Z0-9]').hasMatch(password);

    if (!hasMinLength || !hasUppercase || !hasLowercase || !hasNumber || !hasSpecialChar) {
      Get.snackbar(
        'error'.tr,
        'password_requirements'.tr,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;
      UserCredential userCred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: password,
      );
      String uid = userCred.user!.uid;

      final instructorData = InstructorModel(
        id: uid,
        firstName: firstNameController.text.trim(),
        fatherName: fatherNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        major: majorController.text.trim(),
        department: departmentController.text.trim(),
        phone: phoneController.text.trim(),
      ).toMap();

      await FirebaseFirestore.instance.collection('Instructors').doc(uid).set(instructorData);
      Get.offAllNamed('/instructor_wrapper');
    } on FirebaseAuthException catch (e) {
      Get.snackbar('error'.tr, e.message ?? 'An error occurred', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('error'.tr, e.toString(), backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}