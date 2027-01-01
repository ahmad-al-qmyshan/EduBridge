import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/opportunity_model.dart';

class ManageOpportunitiesController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<OpportunityModel> opportunities = <OpportunityModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToOpportunities();
  }

  void _listenToOpportunities() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    _firestore
        .collection('Opportunities')
        .where('companyId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      final opps = snapshot.docs
          .map((doc) => OpportunityModel.fromMap(doc.data(), doc.id))
          .toList();
      
      // Sort by newest
      opps.sort((a, b) {
        final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });

      opportunities.assignAll(opps);
      isLoading.value = false;
    }, onError: (e) {
      Get.snackbar('Error', 'Failed to load opportunities: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      isLoading.value = false;
    });
  }

  Future<void> deleteOpportunity(String id) async {
    try {
      await _firestore.collection('Opportunities').doc(id).delete();
      Get.snackbar('Success', 'Opportunity deleted successfully.', backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete opportunity: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  void confirmDelete(String id) {
    Get.defaultDialog(
      title: 'delete'.tr == 'delete' ? 'Delete Opportunity' : 'delete'.tr,
      middleText: 'Are you sure you want to delete this opportunity?',
      textConfirm: 'delete'.tr == 'delete' ? 'Delete' : 'delete'.tr,
      textCancel: 'cancel'.tr == 'cancel' ? 'Cancel' : 'cancel'.tr,
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      cancelTextColor: const Color(0xFF6D28D9),
      onConfirm: () {
        Get.back(); // Close dialog
        deleteOpportunity(id);
      },
    );
  }

  Future<void> updateOpportunity(
    String id, {
    required String title,
    required String location,
    required String description,
    required String duration,
    required String salary,
  }) async {
    try {
      await _firestore.collection('Opportunities').doc(id).update({
        'title': title.trim(),
        'location': location.trim(),
        'description': description.trim(),
        'duration': duration.trim(),
        'salary': salary.trim(),
      });
      Get.snackbar('Success', 'Opportunity updated successfully.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update opportunity: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white);
    }
  }

  Future<void> toggleOpportunityStatus(String id, bool currentStatus) async {
    try {
      await _firestore.collection('Opportunities').doc(id).update({
        'isActive': !currentStatus,
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to update status: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }
}