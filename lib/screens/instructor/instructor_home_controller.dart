import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/student_model.dart';

class InstructorHomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State
  final RxList<StudentModel> assignedStudents = <StudentModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAssignedStudents();
  }

  void fetchAssignedStudents() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    _firestore
        .collection('Students') // Using the 'Students' collection as requested
        .where('instructorId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      final students = snapshot.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)).toList();
      
      assignedStudents.assignAll(students);
      isLoading.value = false;
    });
  }
}