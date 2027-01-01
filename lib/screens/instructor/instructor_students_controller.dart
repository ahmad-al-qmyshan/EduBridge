import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/student_model.dart';

class InstructorStudentsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<StudentModel> assignedStudents = <StudentModel>[].obs;
  final RxMap<String, String> studentStatuses = <String, String>{}.obs;
  final RxString selectedFilter = 'All'.obs;
  final RxBool isLoading = true.obs;
  
  final TextEditingController universityIdController = TextEditingController();
  final RxBool isSendingRequest = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAssignedStudents();
  }

  @override
  void onClose() {
    universityIdController.dispose();
    super.onClose();
  }

  List<StudentModel> get filteredStudents {
    if (selectedFilter.value == 'All') return assignedStudents;
    return assignedStudents.where((s) => studentStatuses[s.id] == selectedFilter.value).toList();
  }

  void changeFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<void> fetchAssignedStudents() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        isLoading.value = false;
        return;
      }

      final List<StudentModel> allStudents = [];
      
      final s1 = await _firestore.collection('Students').where('instructorId', isEqualTo: user.uid).get();
      allStudents.addAll(s1.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)));

      final s2 = await _firestore.collection('StudentModel').where('instructorId', isEqualTo: user.uid).get();
      allStudents.addAll(s2.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)));

      final s3 = await _firestore.collection('students').where('instructorId', isEqualTo: user.uid).get();
      allStudents.addAll(s3.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)));

      final uniqueStudents = {for (var s in allStudents) s.id: s}.values.toList();
      assignedStudents.value = uniqueStudents;

      for (var student in uniqueStudents) {
        final appsQuery = await _firestore.collection('Applications')
            .where('studentId', isEqualTo: student.id)
            .get();
        
        bool hasCompleted = false;
        bool hasAccepted = false;
        
        for (var doc in appsQuery.docs) {
          final status = doc.data()['status'];
          if (status == 'Completed' || status == 'Reviewed') hasCompleted = true;
          else if (status == 'Accepted' || status == 'مقبول') hasAccepted = true;
        }
        
        if (hasCompleted) {
          studentStatuses[student.id] = 'Completed';
        } else if (hasAccepted) {
          studentStatuses[student.id] = 'Accepted';
        } else {
          studentStatuses[student.id] = 'Searching';
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load students: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendConnectionRequest() async {
    final uId = universityIdController.text.trim();
    if (uId.isEmpty) {
      Get.snackbar('Error', 'enter_university_id'.tr, backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      isSendingRequest.value = true;
      final user = _auth.currentUser;
      if (user == null) return;

      // 1. Query the student by universityId
      var studentQuery = await _firestore
          .collection('Students')
          .where('universityId', isEqualTo: uId)
          .limit(1)
          .get();

      if (studentQuery.docs.isEmpty) studentQuery = await _firestore.collection('StudentModel').where('universityId', isEqualTo: uId).limit(1).get();
      if (studentQuery.docs.isEmpty) studentQuery = await _firestore.collection('students').where('universityId', isEqualTo: uId).limit(1).get();
      // Legacy sign-ups stored the university ID in `university`.
      if (studentQuery.docs.isEmpty) studentQuery = await _firestore.collection('Students').where('university', isEqualTo: uId).limit(1).get();
      if (studentQuery.docs.isEmpty) studentQuery = await _firestore.collection('StudentModel').where('university', isEqualTo: uId).limit(1).get();
      if (studentQuery.docs.isEmpty) studentQuery = await _firestore.collection('students').where('university', isEqualTo: uId).limit(1).get();

      if (studentQuery.docs.isEmpty) {
        Get.snackbar('Error', 'student_not_found'.tr, backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final studentDoc = studentQuery.docs.first;
      final studentId = studentDoc.id;

      // 2. Check if a request already exists to prevent duplicates
      final existingReq = await _firestore
          .collection('InstructorRequests')
          .where('instructorId', isEqualTo: user.uid)
          .where('studentId', isEqualTo: studentId)
          .where('status', isEqualTo: 'Pending')
          .get();

      if (existingReq.docs.isNotEmpty) {
        Get.snackbar('Notice', 'Request already sent to this student.', backgroundColor: Colors.orange, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
        return;
      }

      // Fetch Instructor Name safely
      String instructorName = 'Unknown Instructor';
      final instDoc = await _firestore.collection('Instructors').doc(user.uid).get();
      if (instDoc.exists) {
        instructorName = instDoc.data()?['fullName'] ?? instDoc.data()?['firstName'] ?? 'Instructor';
      }

      // 3. Create the Connection Request
      final docRef = _firestore.collection('InstructorRequests').doc();
      await docRef.set({
        'requestId': docRef.id,
        'instructorId': user.uid,
        'instructorName': instructorName,
        'studentId': studentId,
        'universityId': uId,
        'status': 'Pending',
        'initiatedBy': 'Instructor',
        'createdAt': FieldValue.serverTimestamp(),
      });

      Get.back(); // Close the dialog
      universityIdController.clear();
      Get.snackbar('Success', 'Request sent successfully!', backgroundColor: const Color(0xFF6D28D9), colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSendingRequest.value = false;
    }
  }
}