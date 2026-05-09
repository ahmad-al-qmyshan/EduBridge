import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/application_model.dart';
import '../../models/student_model.dart';

class CompanyApplicationsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State
  final RxList<ApplicationModel> allApplications = <ApplicationModel>[].obs;
  final RxMap<String, Map<String, dynamic>> studentDetails = <String, Map<String, dynamic>>{}.obs;
  final RxBool isLoading = true.obs;

  final RxInt selectedStatusIndex = 0.obs;

  // Computed getters to filter the lists automatically based on real-time data
  List<ApplicationModel> get pendingApps => allApplications
      .where((a) => a.status == 'Pending' || a.status == 'قيد المراجعة')
      .toList();

  List<ApplicationModel> get currentInterns => allApplications
      .where((a) => a.status == 'Accepted' || a.status == 'مقبول')
      .toList();

  List<ApplicationModel> get completedInterns => allApplications
      .where((a) => a.status == 'Completed' || a.status == 'Reviewed')
      .toList();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is int) {
      selectedStatusIndex.value = Get.arguments as int;
    }
    _listenToCompanyApplications();
  }

  void changeTab(int index) {
    selectedStatusIndex.value = index;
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
      _fetchStudentDetails(applications);
      isLoading.value = false;
    }, onError: (e) {
      print("Error fetching company applications: $e");
      isLoading.value = false;
    });
  }

  Future<void> _fetchStudentDetails(List<ApplicationModel> apps) async {
    final studentIds = apps.map((a) => a.studentId).where((id) => id.isNotEmpty).toSet().toList();
    if (studentIds.isEmpty) return;

    try {
      // جلب بيانات الطالب بشكل دقيق وآمن
      for (var id in studentIds) {
        if (studentDetails.containsKey(id)) continue;
        
        // البحث في كولكشن Students أولاً
        var doc = await _firestore.collection('Students').doc(id).get();
        if (!doc.exists) {
          // البحث في StudentModel كحل احتياطي
          doc = await _firestore.collection('StudentModel').doc(id).get();
        }
        
        if (doc.exists && doc.data() != null) {
          studentDetails[id] = doc.data()!;
        }
      }
    } catch (e) {
      print('Error fetching student details: $e');
    }
  }

  Future<StudentModel?> getStudentDetails(String studentId) async {
    try {
      var doc = await _firestore.collection('Students').doc(studentId).get();
      if (!doc.exists) {
        doc = await _firestore.collection('StudentModel').doc(studentId).get();
      }
      if (doc.exists && doc.data() != null) {
        return StudentModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      print('Error fetching single student details: $e');
    }
    return null;
  }

  Future<void> acceptApplication(ApplicationModel application) async {
    await _updateApplicationStatus(application, 'Accepted', 'Application accepted successfully!');
  }

  Future<void> rejectApplication(ApplicationModel application) async {
    await _updateApplicationStatus(application, 'Rejected', 'Application rejected.');
  }

  Future<void> completeInternship(ApplicationModel application) async {
    await _updateApplicationStatus(application, 'Completed', 'Internship completed successfully!');
  }

  Future<void> _updateApplicationStatus(ApplicationModel application, String newStatus, String successMessage) async {
    try {
      // 1. Update the status in the Applications collection
      await _firestore.collection('Applications').doc(application.id).update({
        'status': newStatus,
      });

      // 2. Automatically notify the student about the status update
      await _firestore.collection('Notifications').add({
        'userId': application.studentId, // Unified generic receiver ID
        'studentId': application.studentId, // Kept for backwards compatibility
        'title': 'Application Update',
        'body': 'Your application for "${application.opportunityTitle ?? 'the opportunity'}" has been $newStatus.',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
        'type': 'application_status',
      });

      // 3. Show success snackbar
      Get.snackbar(
        'Success',
        successMessage,
        backgroundColor: newStatus == 'Accepted' ? Colors.green : Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to update application status: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> launchProfileUrl(String? urlString) async {
    if (urlString == null || urlString.trim().isEmpty) {
      Get.snackbar('Notice', 'Link not provided by the student.', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orangeAccent, colorText: Colors.white);
      return;
    }
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        Get.snackbar('Error', 'Could not launch link.', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Invalid URL format.', snackPosition: SnackPosition.BOTTOM);
    }
  }
}