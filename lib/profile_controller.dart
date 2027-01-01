import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive state variables
  var isLoading = true.obs;
  var isSaving = false.obs;

  // Reactive profile data
  var firstName = ''.obs;
  var lastName = ''.obs;
  var email = ''.obs;
  var phone = ''.obs;
  var major = ''.obs;
  var gpa = 0.0.obs;
  var cvLink = ''.obs;
  var linkedIn = ''.obs;

  // Text controllers for the edit form
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController cvController;
  late TextEditingController linkedInController;

  @override
  void onInit() {
    super.onInit();
    phoneController = TextEditingController();
    emailController = TextEditingController();
    cvController = TextEditingController();
    linkedInController = TextEditingController();
    fetchProfile();
  }

  @override
  void onClose() {
    phoneController.dispose();
    emailController.dispose();
    cvController.dispose();
    linkedInController.dispose();
    super.onClose();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) return;

      var doc = await _firestore.collection('Students').doc(user.uid).get();
      if (!doc.exists) doc = await _firestore.collection('StudentModel').doc(user.uid).get();
      if (!doc.exists) doc = await _firestore.collection('students').doc(user.uid).get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        firstName.value = data['firstName'] ?? '';
        lastName.value = data['lastName'] ?? '';
        email.value = data['email'] ?? user.email ?? '';
        phone.value = data['phone'] ?? '';
        major.value = data['major'] ?? '';
        gpa.value = (data['gpa'] as num?)?.toDouble() ?? 0.0;
        cvLink.value = data['cvLink'] ?? '';
        linkedIn.value = data['linkedIn'] ?? '';
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile() async {
    try {
      isSaving.value = true;
      final user = _auth.currentUser;
      if (user == null) return;

      final updatedData = {
        'phone': phoneController.text.trim(),
        'email': emailController.text.trim(), // Note: Updates Firestore DB only.
        'cvLink': cvController.text.trim(),
        'linkedIn': linkedInController.text.trim(),
      };

      final profileDoc = await _firestore.collection('Students').doc(user.uid).get();
      final collection = profileDoc.exists
          ? 'Students'
          : (await _firestore.collection('StudentModel').doc(user.uid).get()).exists
              ? 'StudentModel'
              : 'students';
      await _firestore.collection(collection).doc(user.uid).set(updatedData, SetOptions(merge: true));

      // Instantly update local UI reactive variables
      phone.value = updatedData['phone']!;
      email.value = updatedData['email']!;
      cvLink.value = updatedData['cvLink']!;
      linkedIn.value = updatedData['linkedIn']!;

      Get.back(); // Close the BottomSheet
      Get.snackbar('Success', 'Profile updated successfully', backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), backgroundColor: Colors.red, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSaving.value = false;
    }
  }
}