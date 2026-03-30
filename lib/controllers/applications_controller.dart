import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/application_model.dart';

class ApplicationsController extends GetxController {
  // Reactive variable to track the currently selected tab index
  final selectedTabIndex = 0.obs;

  // Dummy data list for now (connect to Firestore later)
  final allApplications = <ApplicationModel>[].obs;

  // Reactive list specifically for pending applications
  var pendingApplications = <ApplicationModel>[].obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Tab change method
  void changeTab(int index) {
    selectedTabIndex.value = index;
  }

  // Computed getters to display counts on the chips
  int get allCount => allApplications.length;
  int get submittedCount => allApplications.where((a) => a.status == 'مقدم' || a.status == 'Submitted').length;
  int get inReviewCount => allApplications.where((a) => a.status == 'قيد المراجعة' || a.status == 'In Review' || a.status == 'Pending').length;
  int get acceptedCount => allApplications.where((a) => a.status == 'مقبول' || a.status == 'Accepted').length;
  int get rejectedCount => allApplications.where((a) => a.status == 'مرفوض' || a.status == 'Rejected').length;

  @override
  void onInit() {
    super.onInit();
    fetchApplications();
  }

  // ===========================================================================
  // Fetch All Applications
  // ===========================================================================
  Future<void> fetchApplications() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) return;

      final String studentId = user.uid;

      // Query all applications strictly matching the current user
      final snapshot = await _firestore
          .collection('Applications')
          .where('studentId', isEqualTo: studentId)
          .get();

      final apps = snapshot.docs.map((doc) => ApplicationModel.fromMap(doc.data(), doc.id)).toList();
      
      // Assign to reactive lists for instant global UI updates
      allApplications.assignAll(apps);
      pendingApplications.assignAll(apps.where((a) => a.status == 'Pending' || a.status == 'قيد المراجعة' || a.status == 'In Review').toList());

    } catch (e) {
      // Note: If the error says "Missing or insufficient permissions", please check your Firestore Security Rules.
      print('Firestore Error: $e'); 
    }
  }

  // ===========================================================================
  // Submit Application
  // ===========================================================================
  Future<void> submitApplication({
    required String opportunityId,
    required String companyId,
    required String opportunityTitle,
  }) async {
    print('--- APPLY BUTTON CLICKED ---');
    
    try {
      if (opportunityId.isEmpty || companyId.isEmpty || opportunityTitle.isEmpty) {
        Get.snackbar('Error', 'Missing required data');
        return;
      }

      final User? user = _auth.currentUser;
      if (user == null) {
        throw Exception("User is not logged in.");
      }

      final String studentId = user.uid;

      // 1. Prevent Duplicate Applications
      final existingApplication = await _firestore
          .collection('Applications')
          .where('studentId', isEqualTo: studentId)
          .where('opportunityId', isEqualTo: opportunityId)
          .limit(1)
          .get();

      if (existingApplication.docs.isNotEmpty) {
        Get.snackbar('تنبيه', 'لقد قمت بالتقديم على هذه الفرصة مسبقاً');
        return;
      }

      // 1. Fetch student details to extract the studentName safely
      String studentName = "Unknown Student";
      final studentDoc = await _firestore.collection('StudentModel').doc(studentId).get();
      if (studentDoc.exists && studentDoc.data() != null) {
        final data = studentDoc.data()!;
        studentName = "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}".trim();
      }

      // 2. Generate a unique document ID
      final docRef = _firestore.collection('Applications').doc();
      final String applicationId = docRef.id;

      // 3. Prepare data matching exactly what was requested, 
      // Plus cvUrl & appliedDate mapped to satisfy existing ApplicationModel schema bindings
      final DateTime now = DateTime.now();
      
      final Map<String, dynamic> applicationData = {
        'id': applicationId,
        'opportunityId': opportunityId,
        'studentId': studentId,
        'companyId': companyId,
        'studentName': studentName,
        'opportunityTitle': opportunityTitle,
        'status': 'Pending',
        'appliedAt': now,           // As explicitly requested
        'appliedDate': now,         // Mapped for ApplicationModel.fromMap compatibility
        'cvUrl': '',                // Required by your ApplicationModel schema
      };

      // 4. Write to the exactly named "Applications" collection
      await docRef.set(applicationData);

      // 2. Auto-Update UI after Submission
      // Create a model instance to add to the local list for instant UI update
      final newApplication = ApplicationModel(
        id: applicationId,
        opportunityId: opportunityId,
        studentId: studentId,
        companyId: companyId,
        status: 'Pending',
        appliedDate: now,
        cvUrl: '', // From schema
        studentName: studentName,
        opportunityTitle: opportunityTitle,
      );
      pendingApplications.insert(0, newApplication);
      allApplications.insert(0, newApplication); // To update counters

      // 5. Success Snackbar with UI Kit's Primary Accent Color
      Get.snackbar(
        'Success',
        'Application submitted successfully!',
        backgroundColor: const Color(0xFF2196F3),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

    } catch (e) {
      // 6. Log and display the error for debugging
      print("❌ Error submitting application: $e");

      Get.snackbar(
        'Firebase Error',
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}