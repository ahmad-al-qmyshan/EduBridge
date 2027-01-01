import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../models/student_model.dart';
import '../models/opportunity_model.dart';

class HomeStudentController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Rx<StudentModel?> student = Rx<StudentModel?>(null);
  final isLoading = true.obs;

  final inReviewCount = 0.obs;
  final acceptedCount = 0.obs;
  final rejectedCount = 0.obs;

  final isInReviewHovered = false.obs;
  final isAcceptedHovered = false.obs;
  final isRejectedHovered = false.obs;

  final featuredOpportunities = <OpportunityModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchStudentData();
  }

  Future<void> fetchStudentData() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) return;

      final studentId = user.uid;

      // Fetch student profile data
      var studentDoc = await _firestore.collection('Students').doc(studentId).get();
      if (!studentDoc.exists) {
        studentDoc = await _firestore.collection('StudentModel').doc(studentId).get();
      }
      if (!studentDoc.exists) {
        studentDoc = await _firestore.collection('students').doc(studentId).get();
      }

      if (studentDoc.exists && studentDoc.data() != null) {
        student.value = StudentModel.fromMap(studentDoc.data()!, studentDoc.id);
      }

      // Fetch applications to accurately calculate dynamic statistics 
      final applicationsSnapshot = await _firestore
          .collection('Applications')
          .where('studentId', isEqualTo: studentId)
          .get();

      int inReview = 0;
      int accepted = 0;
      int rejected = 0;

      for (var doc in applicationsSnapshot.docs) {
        final status = doc.data()['status']?.toString() ?? '';
        if (status == 'قيد المراجعة' || status == 'In Review' || status == 'Pending' || status == 'مقدم' || status == 'Submitted') {
          inReview++;
        } else if (status == 'مقبول' || status == 'Accepted') {
          accepted++;
        } else if (status == 'مرفوض' || status == 'Rejected') {
          rejected++;
        }
      }

      inReviewCount.value = inReview;
      acceptedCount.value = accepted;
      rejectedCount.value = rejected;

      // Fetch featured opportunities list
      final oppSnapshot = await _firestore.collection('Opportunities').where('isActive', isEqualTo: true).limit(5).get();
      featuredOpportunities.value = oppSnapshot.docs
          .map((doc) => OpportunityModel.fromMap(doc.data(), doc.id))
          .toList();

    } catch (e) {
      Get.snackbar('Error', 'Failed to load dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }
}