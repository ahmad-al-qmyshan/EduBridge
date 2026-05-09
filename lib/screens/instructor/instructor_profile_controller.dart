import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/instructor_model.dart';

class InstructorProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State
  final Rx<InstructorModel?> instructorData = Rx<InstructorModel?>(null);
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInstructorProfile();
  }

  Future<void> fetchInstructorProfile() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        isLoading.value = false;
        return;
      }

      // Attempt to fetch from 'Instructors' collection
      final doc = await _firestore.collection('Instructors').doc(user.uid).get();
      
      if (doc.exists && doc.data() != null) {
        instructorData.value = InstructorModel.fromMap(doc.data()!, doc.id);
      } else {
        // Fallback: Check if stored in 'InstructorModel' like other roles
        final fallbackDoc = await _firestore.collection('InstructorModel').doc(user.uid).get();
        if (fallbackDoc.exists && fallbackDoc.data() != null) {
          instructorData.value = InstructorModel.fromMap(fallbackDoc.data()!, fallbackDoc.id);
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load instructor profile: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    Get.offAllNamed('/welcome');
  }
}