import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/student_model.dart';

class InstructorMessagesController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<StudentModel> assignedStudents = <StudentModel>[].obs;
  final RxBool isLoading = true.obs;

  String get currentUserId => _auth.currentUser?.uid ?? '';

  @override
  void onInit() {
    super.onInit();
    fetchAssignedStudents();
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
    } catch (e) {
      Get.snackbar('Error', 'Failed to load students for messages: $e');
    } finally {
      isLoading.value = false;
    }
  }
}