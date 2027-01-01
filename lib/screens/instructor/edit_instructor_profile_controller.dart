import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'instructor_profile_controller.dart';

class EditInstructorProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final firstNameController = TextEditingController();
  final fatherNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final majorController = TextEditingController();
  final departmentController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initData();
  }

  void _initData() {
    if (Get.isRegistered<InstructorProfileController>()) {
      final instructor = Get.find<InstructorProfileController>().instructorData.value;
      if (instructor != null) {
        firstNameController.text = instructor.firstName;
        fatherNameController.text = instructor.fatherName;
        lastNameController.text = instructor.lastName;
        majorController.text = instructor.major;
        departmentController.text = instructor.department;
        phoneController.text = instructor.phone;
        emailController.text = instructor.email;
      }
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
    super.onClose();
  }

  Future<void> updateProfile() async {
    try {
      isSaving.value = true;
      final user = _auth.currentUser;
      if (user == null) throw Exception("User not authenticated.");

      final updatedData = {
        'firstName': firstNameController.text.trim(),
        'fatherName': fatherNameController.text.trim(),
        'lastName': lastNameController.text.trim(),
        'fullName': '${firstNameController.text.trim()} ${fatherNameController.text.trim()} ${lastNameController.text.trim()}'.trim(),
        'major': majorController.text.trim(),
        'department': departmentController.text.trim(),
        'phone': phoneController.text.trim(),
      };

      await _firestore.collection('Instructors').doc(user.uid).set(updatedData, SetOptions(merge: true));

      if (Get.isRegistered<InstructorProfileController>()) {
        Get.find<InstructorProfileController>().fetchInstructorProfile();
      }

      Get.back();
      Get.snackbar('Success', 'Profile updated successfully!', backgroundColor: const Color(0xFF6D28D9), colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSaving.value = false;
    }
  }
}