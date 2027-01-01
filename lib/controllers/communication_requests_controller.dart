import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/instructor_model.dart';
import '../instructor_home_controller.dart';
import '../screens/instructor/instructor_students_controller.dart';
import '../instructor_messages_controller.dart';

class CommunicationRequestsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<Map<String, dynamic>> pendingRequests = <Map<String, dynamic>>[].obs;
  String currentUserRole = '';
  
  final RxString currentInstructorId = ''.obs;
  final RxBool hasSentPendingRequest = false.obs;
  final RxList<InstructorModel> instructorsList = <InstructorModel>[].obs;
  final RxString selectedInstructorIdToRequest = ''.obs;
  final RxBool isSendingInstructorRequest = false.obs;
  
  final TextEditingController searchInstructorController = TextEditingController();
  final Rx<InstructorModel?> searchedInstructor = Rx<InstructorModel?>(null);
  final RxString searchError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _determineRoleAndFetchRequests();
  }
  
  @override
  void onClose() {
    searchInstructorController.dispose();
    super.onClose();
  }

  Future<void> _determineRoleAndFetchRequests() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Check if Student
    var studentDoc = await _firestore.collection('Students').doc(user.uid).get();
    if (!studentDoc.exists) studentDoc = await _firestore.collection('StudentModel').doc(user.uid).get();
    if (!studentDoc.exists) studentDoc = await _firestore.collection('students').doc(user.uid).get();
    
    if (studentDoc.exists) {
      currentUserRole = 'Student';
      _listenToRequestsForStudent(user.uid);
      _fetchInstructors();
      return;
    }

    // Check if Instructor
    var instructorDoc = await _firestore.collection('Instructors').doc(user.uid).get();
    if (!instructorDoc.exists) instructorDoc = await _firestore.collection('InstructorModel').doc(user.uid).get();
    
    if (instructorDoc.exists) {
      currentUserRole = 'Instructor';
      _listenToRequestsForInstructor(user.uid);
      return;
    }
  }

  void _listenToRequestsForStudent(String uid) {
    // استماع لحظي لتحديث حالة المشرف إذا تم القبول لتحديث الشاشة تلقائياً
    _firestore.collection('Students').doc(uid).snapshots().listen((doc) {
      if (doc.exists) {
        currentInstructorId.value = doc.data()?['instructorId'] ?? '';
      } else {
        _firestore.collection('StudentModel').doc(uid).snapshots().listen((fallbackDoc) {
          if (fallbackDoc.exists) {
            currentInstructorId.value = fallbackDoc.data()?['instructorId'] ?? '';
          } else {
            _firestore.collection('students').doc(uid).snapshots().listen((fallbackDoc2) {
              if (fallbackDoc2.exists) {
                currentInstructorId.value = fallbackDoc2.data()?['instructorId'] ?? '';
              }
            });
          }
        });
      }
    });

    _firestore.collection('InstructorRequests')
        .where('studentId', isEqualTo: uid)
        .where('status', isEqualTo: 'Pending')
        .snapshots().listen((snapshot) {
      final incoming = snapshot.docs.where((doc) => doc.data()['initiatedBy'] != 'Student').toList();
      final outgoing = snapshot.docs.where((doc) => doc.data()['initiatedBy'] == 'Student').toList();
      
      pendingRequests.value = incoming.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      hasSentPendingRequest.value = outgoing.isNotEmpty;
    });
  }

  void _listenToRequestsForInstructor(String uid) {
    _firestore.collection('InstructorRequests')
        .where('instructorId', isEqualTo: uid)
        .where('status', isEqualTo: 'Pending')
        .where('initiatedBy', isEqualTo: 'Student')
        .snapshots().listen((snapshot) {
      pendingRequests.value = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  Future<void> _fetchInstructors() async {
    try {
      final List<InstructorModel> allInstructors = [];
      final snapshot = await _firestore.collection('Instructors').get();
      if (snapshot.docs.isNotEmpty) {
        allInstructors.addAll(snapshot.docs.map((doc) => InstructorModel.fromMap(doc.data(), doc.id)));
      }
      final fallbackSnapshot = await _firestore.collection('InstructorModel').get();
      if (fallbackSnapshot.docs.isNotEmpty) {
        allInstructors.addAll(fallbackSnapshot.docs.map((doc) => InstructorModel.fromMap(doc.data(), doc.id)));
      }
      final uniqueInstructors = {for (var i in allInstructors) i.id: i}.values.toList();
      instructorsList.assignAll(uniqueInstructors);
    } catch (e) {
      debugPrint('Error fetching instructors: $e');
    }
  }

  void searchInstructor() {
    final query = searchInstructorController.text.trim();
    if (query.isEmpty) {
      searchError.value = 'enter_academic_id'.tr;
      searchedInstructor.value = null;
      selectedInstructorIdToRequest.value = '';
      return;
    }

    try {
      final instructor = instructorsList.firstWhere((i) => i.id == query || i.phone == query || i.email == query || i.department == query);
      searchedInstructor.value = instructor;
      selectedInstructorIdToRequest.value = instructor.id;
      searchError.value = '';
    } catch (e) {
      searchedInstructor.value = null;
      selectedInstructorIdToRequest.value = '';
      searchError.value = 'instructor_not_found'.tr;
    }
  }

  Future<void> sendRequestToInstructor() async {
    final String iId = selectedInstructorIdToRequest.value;
    if (iId.isEmpty) {
      Get.snackbar('error'.tr, 'select_instructor'.tr, backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final user = _auth.currentUser;
    if (user == null) return;

    try {
      isSendingInstructorRequest.value = true;
      final instructor = instructorsList.firstWhere((i) => i.id == iId);

      final existingReq = await _firestore
          .collection('InstructorRequests')
          .where('studentId', isEqualTo: user.uid)
          .where('instructorId', isEqualTo: iId)
          .where('status', isEqualTo: 'Pending')
          .get();

      if (existingReq.docs.isNotEmpty) {
        Get.snackbar('error'.tr, 'Request already sent to this instructor.', backgroundColor: Colors.orange, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
        return;
      }

      String studentName = 'Student';
      var studentDoc = await _firestore.collection('Students').doc(user.uid).get();
      if(!studentDoc.exists) studentDoc = await _firestore.collection('StudentModel').doc(user.uid).get();
      if(studentDoc.exists) studentName = '${studentDoc.data()?['firstName'] ?? ''} ${studentDoc.data()?['lastName'] ?? ''}'.trim();

      final docRef = _firestore.collection('InstructorRequests').doc();
      await docRef.set({
        'requestId': docRef.id, 'instructorId': instructor.id, 'instructorName': instructor.name,
        'studentId': user.uid, 'studentName': studentName, 'status': 'Pending',
        'initiatedBy': 'Student', 'createdAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar('success'.tr, 'request_sent_successfully'.tr, backgroundColor: const Color(0xFF6D28D9), colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('error'.tr, 'Failed to send request: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSendingInstructorRequest.value = false;
    }
  }

  Future<void> acceptRequest(String requestId, String relatedUserId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore.collection('InstructorRequests').doc(requestId).update({'status': 'Accepted'});

      String studentIdToUpdate = currentUserRole == 'Student' ? user.uid : relatedUserId;
      String instructorIdToSet = currentUserRole == 'Student' ? relatedUserId : user.uid;

      var studentDoc = await _firestore.collection('Students').doc(studentIdToUpdate).get();
      if (studentDoc.exists) {
        await _firestore.collection('Students').doc(studentIdToUpdate).update({'instructorId': instructorIdToSet});
      } else {
        var fallbackDoc = await _firestore.collection('StudentModel').doc(studentIdToUpdate).get();
        if (fallbackDoc.exists) {
          await _firestore.collection('StudentModel').doc(studentIdToUpdate).update({'instructorId': instructorIdToSet});
        }
        else {
          var f2 = await _firestore.collection('students').doc(studentIdToUpdate).get();
          if (f2.exists) {
            await _firestore.collection('students').doc(studentIdToUpdate).update({'instructorId': instructorIdToSet});
          }
        }
      }

      Get.snackbar('Success', 'Request accepted!', backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      
      // تحديث بيانات المشرف فوراً في الخلفية لعرض الطالب الجديد في جميع الصفحات
      if (currentUserRole == 'Instructor') {
        if (Get.isRegistered<InstructorHomeController>()) {
          Get.find<InstructorHomeController>().fetchDashboardData();
        }
        if (Get.isRegistered<InstructorStudentsController>()) {
          Get.find<InstructorStudentsController>().fetchAssignedStudents();
        }
        if (Get.isRegistered<InstructorMessagesController>()) {
          Get.find<InstructorMessagesController>().fetchAssignedStudents();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to accept request: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> declineRequest(String requestId) async {
    try {
      await _firestore.collection('InstructorRequests').doc(requestId).update({'status': 'Declined'});
      Get.snackbar('Notice', 'Request declined.', backgroundColor: Colors.orange, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to decline request: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }
}