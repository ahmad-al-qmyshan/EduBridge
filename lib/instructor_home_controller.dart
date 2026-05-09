import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/student_model.dart';

class InstructorHomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<StudentModel> assignedStudents = <StudentModel>[].obs;
  final RxInt acceptedStudentsCount = 0.obs;
  final RxInt completedStudentsCount = 0.obs;
  final RxBool isLoading = true.obs;

  // Computed Getters for statistics
  int get totalStudents => assignedStudents.length;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) return;

      final List<StudentModel> allStudents = [];
      
      final s1 = await _firestore.collection('Students').where('instructorId', isEqualTo: user.uid).get();
      allStudents.addAll(s1.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)));

      final s2 = await _firestore.collection('StudentModel').where('instructorId', isEqualTo: user.uid).get();
      allStudents.addAll(s2.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)));

      final s3 = await _firestore.collection('students').where('instructorId', isEqualTo: user.uid).get();
      allStudents.addAll(s3.docs.map((doc) => StudentModel.fromMap(doc.data(), doc.id)));

      final uniqueStudents = {for (var s in allStudents) s.id: s}.values.toList();
      assignedStudents.value = uniqueStudents;

      int accepted = 0;
      int completed = 0;

      for (var student in assignedStudents) {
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
          completed++;
        } else if (hasAccepted) {
          accepted++;
        }
      }
      acceptedStudentsCount.value = accepted;
      completedStudentsCount.value = completed;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }
}