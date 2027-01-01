import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/instructor_model.dart';
import '../../core/password_policy.dart';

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
    final strength = PasswordPolicy.strength(value);
    passwordStrength.value = strength;
    strengthLabel.value = strength < 0.6
        ? 'strength_weak'.tr
        : strength < 1.0
            ? 'strength_medium'.tr
            : 'strength_strong'.tr;
  }

  Future<void> signUp() async {
    if (!formKey.currentState!.validate()) return;

    // Step 2: Strictly validate the password against the strong RegEx
    final String password = passwordController.text;
    if (!PasswordPolicy.isValid(password)) {
      Get.snackbar('error'.tr, 'password_requirements'.tr, backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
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