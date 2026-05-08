import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'company_profile_controller.dart';

class EditCompanyProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final nameController = TextEditingController();
  final cityController = TextEditingController();
  final sectorController = TextEditingController();
  final googleMapsUrlController = TextEditingController();
  final descriptionController = TextEditingController();
  final websiteUrlController = TextEditingController();

  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initData();
  }

  void _initData() {
    // Get current company from the existing profile controller if available
    if (Get.isRegistered<CompanyProfileController>()) {
      final company = Get.find<CompanyProfileController>().company.value;
      if (company != null) {
        nameController.text = company.name;
        cityController.text = company.city;
        sectorController.text = company.sector;
        googleMapsUrlController.text = company.googleMapsUrl;
        descriptionController.text = company.description ?? '';
        websiteUrlController.text = company.websiteUrl ?? '';
      }
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    cityController.dispose();
    sectorController.dispose();
    googleMapsUrlController.dispose();
    descriptionController.dispose();
    websiteUrlController.dispose();
    super.onClose();
  }

  Future<void> updateProfile() async {
    try {
      isSaving.value = true;
      final user = _auth.currentUser;
      if (user == null) throw Exception("User not authenticated.");

      final updatedData = {
        'name': nameController.text.trim(),
        'companyName': nameController.text.trim(), // Update both if needed for backward compatibility
        'city': cityController.text.trim(),
        'sector': sectorController.text.trim(),
        'googleMapsUrl': googleMapsUrlController.text.trim(),
        'description': descriptionController.text.trim(),
        'websiteUrl': websiteUrlController.text.trim(),
      };

      // Try to update standard 'Companies' collection or fallback to variations
      final companyDoc = await _firestore.collection('Companies').doc(user.uid).get();
      if (companyDoc.exists) {
        await _firestore.collection('Companies').doc(user.uid).update(updatedData);
      } else {
        final fallbackDoc = await _firestore.collection('CompanyModel').doc(user.uid).get();
        if (fallbackDoc.exists) {
          await _firestore.collection('CompanyModel').doc(user.uid).update(updatedData);
        } else {
          await _firestore.collection('companies').doc(user.uid).update(updatedData);
        }
      }

      // Refresh data in profile controller so the UI updates
      if (Get.isRegistered<CompanyProfileController>()) {
        Get.find<CompanyProfileController>().fetchCompanyProfile();
      }

      Get.back();
      Get.snackbar(
        'Success',
        'Profile updated successfully!',
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }
}