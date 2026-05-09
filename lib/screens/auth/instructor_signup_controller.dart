import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/instructor_model.dart';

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

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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

  Future<void> signUp() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final instructor = InstructorModel(
        id: userCredential.user!.uid,
        firstName: firstNameController.text.trim(),
        fatherName: fatherNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        major: majorController.text.trim(),
        department: departmentController.text.trim(),
        phone: phoneController.text.trim(),
      );

      // Save strictly to Instructors collection as requested
      await _firestore.collection('Instructors').doc(instructor.id).set(instructor.toMap());

      Get.offAllNamed('/instructor_wrapper');
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}