import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/application_model.dart';

class CompanyApplicationsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State
  final RxList<ApplicationModel> allApplications = <ApplicationModel>[].obs;
  final RxBool isLoading = true.obs;

  // Computed getters to filter the lists automatically based on real-time data
  List<ApplicationModel> get pendingApplications => allApplications
      .where((a) => a.status == 'Pending' || a.status == 'قيد المراجعة')
      .toList();

  List<ApplicationModel> get acceptedApplications => allApplications
      .where((a) => a.status == 'Accepted' || a.status == 'مقبول')
      .toList();

  List<ApplicationModel> get rejectedApplications => allApplications
      .where((a) => a.status == 'Rejected' || a.status == 'مرفوض')
      .toList();

  @override
  void onInit() {
    super.onInit();
    _listenToCompanyApplications();
  }

  void _listenToCompanyApplications() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      
      final applications = snapshot.docs
          .map((doc) => ApplicationModel.fromMap(doc.data(), doc.id))
          .toList();

      // Sort locally: newest applications appear first
      applications.sort((a, b) => b.appliedDate.compareTo(a.appliedDate));
      
      allApplications.assignAll(applications);
      isLoading.value = false;
    }, onError: (e) {
      print("Error fetching company applications: $e");
      isLoading.value = false;
    });
  }

  Future<void> updateApplicationStatus(ApplicationModel application, String newStatus) async {
    try {
      // 1. Update the status in the Applications collection
      await _firestore.collection('Applications').doc(application.id).update({
        'status': newStatus,
      });

      // 2. Automatically notify the student about the status update
      await _firestore.collection('Notifications').add({
        'studentId': application.studentId,
        'title': 'Application Update',
        'body': 'Your application for "${application.opportunityTitle ?? 'the opportunity'}" has been $newStatus.',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
        'type': 'application_status',
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to update application status: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }
}