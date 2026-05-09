import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/application_model.dart';
import '../../models/student_model.dart';

class InstructorStudentDetailsController extends GetxController {
  final StudentModel student;
  InstructorStudentDetailsController({required this.student});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<ApplicationModel?> application = Rx<ApplicationModel?>(null);
  final RxList<ApplicationModel> studentApplications = <ApplicationModel>[].obs;
  final Rx<Map<String, dynamic>?> review = Rx<Map<String, dynamic>?>(null);
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStudentActivity();
  }

  Future<void> fetchStudentActivity() async {
    try {
      isLoading.value = true;

      // 1. Fetch the most recent application for the student
      final appSnapshot = await _firestore
          .collection('Applications')
          .where('studentId', isEqualTo: student.id)
          .orderBy('appliedAt', descending: true)
          .get();

      if (appSnapshot.docs.isNotEmpty) {
        final appsList = appSnapshot.docs.map((doc) => ApplicationModel.fromMap(doc.data(), doc.id)).toList();
        studentApplications.assignAll(appsList);
        
        // Retain the most recent application for evaluation logic
        application.value = appsList.first;

        // 2. If the most recent application is completed or reviewed, fetch the review
        final status = application.value?.status;
        if (status == 'Completed' || status == 'Reviewed') {
          final reviewSnapshot = await _firestore
              .collection('Reviews')
              .where('studentId', isEqualTo: student.id)
              .where('companyId', isEqualTo: application.value!.companyId)
              .limit(1)
              .get();

          if (reviewSnapshot.docs.isNotEmpty) {
            review.value = reviewSnapshot.docs.first.data();
          }
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load student details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> launchProfileUrl(String? urlString, String name) async {
    if (urlString == null || urlString.trim().isEmpty) {
      Get.snackbar('Missing Link', 'Student has not provided a $name link.', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      Get.snackbar('Error', 'Could not launch $urlString', snackPosition: SnackPosition.BOTTOM);
    }
  }
}