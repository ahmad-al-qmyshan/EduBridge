import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/student_model.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- State Management ---
  final Rx<StudentModel?> currentStudent = Rx<StudentModel?>(null);
  final RxBool isLoading = true.obs;
  final RxInt calculatedCompleteness = 0.obs;

  // --- Lifecycle ---
  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  // --- Fetch Logic ---
  Future<void> fetchUserProfile() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        // Handle not logged in state
        isLoading.value = false;
        return;
      }

      // Note: Using 'StudentModel' collection to match existing app logic
      final docSnapshot = await _firestore.collection('StudentModel').doc(user.uid).get();

      if (docSnapshot.exists) {
        final student = StudentModel.fromMap(docSnapshot.data()!, docSnapshot.id);
        currentStudent.value = student;
        _calculateCompleteness(student);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch profile data: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // --- Dynamic Calculations ---
  void _calculateCompleteness(StudentModel student) {
    int totalFields = 8;
    int filledFields = 0;

    if (student.firstName.isNotEmpty) filledFields++;
    if (student.major.isNotEmpty) filledFields++;
    if (student.university.isNotEmpty) filledFields++;
    if (student.about.isNotEmpty) filledFields++;
    if (student.skills.isNotEmpty) filledFields++;
    if (student.linkedInUrl.isNotEmpty) filledFields++;
    if (student.cvUrl.isNotEmpty) filledFields++;
    if (student.phone.isNotEmpty) filledFields++;

    calculatedCompleteness.value = ((filledFields / totalFields) * 100).toInt();
  }

  // --- Update Logic ---
  Future<void> updateUserProfile(StudentModel updatedData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception("User not authenticated.");
      }

      // Note: Using 'StudentModel' collection to match existing app logic
      await _firestore.collection('StudentModel').doc(user.uid).update(updatedData.toMap());

      // Update local state to reflect changes immediately
      currentStudent.value = updatedData;
      _calculateCompleteness(updatedData);

      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }
}