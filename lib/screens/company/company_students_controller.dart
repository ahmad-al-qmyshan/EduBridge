import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/application_model.dart';
import '../../models/student_model.dart';

class CompanyStudentsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State
  final RxList<ApplicationModel> currentStudents = <ApplicationModel>[].obs;
  final RxList<ApplicationModel> newApplicants = <ApplicationModel>[].obs;
  final RxMap<String, StudentModel> studentDetails = <String, StudentModel>{}.obs;

  final RxBool isLoading = true.obs;
  final RxBool isSending = false.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToStudents();
  }

  void _listenToStudents() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) async {
      
      List<ApplicationModel> accepted = [];
      List<ApplicationModel> pending = [];
      Set<String> studentIdsToFetch = {};

      for (var doc in snapshot.docs) {
        final app = ApplicationModel.fromMap(doc.data(), doc.id);
        if (app.studentId.isNotEmpty) {
          studentIdsToFetch.add(app.studentId);
        }
        
        if (app.status == 'Accepted' || app.status == 'مقبول') {
          accepted.add(app);
        } else if (app.status == 'Pending' || app.status == 'قيد المراجعة' || app.status == 'مقدم') {
          pending.add(app);
        }
      }

      // Fetch detailed student data (Major, GPA, etc.) in chunks to avoid Firestore whereIn limits
      if (studentIdsToFetch.isNotEmpty) {
        final idsList = studentIdsToFetch.toList();
        for (var i = 0; i < idsList.length; i += 10) {
          final chunk = idsList.sublist(i, i + 10 > idsList.length ? idsList.length : i + 10);
          if (chunk.isNotEmpty) {
            final studentsSnap = await _firestore.collection('Students').where(FieldPath.documentId, whereIn: chunk).get();
            for (var sDoc in studentsSnap.docs) {
              studentDetails[sDoc.id] = StudentModel.fromMap(sDoc.data(), sDoc.id);
            }
          }
        }
      }

      currentStudents.assignAll(accepted);
      newApplicants.assignAll(pending);
      isLoading.value = false;
    }, onError: (e) {
      Get.snackbar("Error", "Failed to load students: $e");
      isLoading.value = false;
    });
  }

  Future<void> sendBroadcastMessage(List<ApplicationModel> targetList, String messageContent) async {
    if (messageContent.trim().isEmpty || targetList.isEmpty) return;
    isSending.value = true;
    try {
      final uid = _auth.currentUser?.uid;
      final batch = _firestore.batch();
      
      for (var app in targetList) {
        final docRef = _firestore.collection('Messages').doc();
        batch.set(docRef, {
          'senderId': uid,
          'receiverId': app.studentId,
          'content': messageContent.trim(),
          'timestamp': FieldValue.serverTimestamp(),
          'isRead': false,
        });
      }
      
      await batch.commit();
      Get.back(); // Close bottom sheet
      Get.snackbar('Success', 'Broadcast message sent successfully!', backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSending.value = false;
    }
  }
}