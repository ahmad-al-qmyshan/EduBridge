import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/// Helper model for combining data from Applications and Students collections.
class ApplicantInfo {
  final String name;
  final String major;
  final double gpa;

  ApplicantInfo({required this.name, required this.major, required this.gpa});
}

/// Controller for the Company Dashboard (Home Screen).
/// Fetches and manages all data required for the company's home view.
class HomeCompanyController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Reactive State Variables ---
  final isLoading = true.obs;
  final totalOpportunities = 0.obs;
  final totalApplications = 0.obs;
  final currentStudents = 0.obs;
  final recentApplicants = <ApplicantInfo>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  /// Fetches all dashboard data from Firestore in parallel.
  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        // If no user is logged in, stop loading and return.
        isLoading.value = false;
        return;
      }
      final companyId = user.uid;

      // Fetch all data in parallel for better performance.
      await Future.wait([
        _fetchStatistics(companyId),
        _fetchRecentApplicants(companyId),
      ]);

    } catch (e) {
      Get.snackbar("Error", "Failed to load dashboard data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetches the aggregate counts (opportunities, pending, accepted) for the stat cards.
  Future<void> _fetchStatistics(String companyId) async {
    // 1. Fetch active opportunities count using the more efficient .count()
    final opportunitiesSnapshot = await _firestore
        .collection('Opportunities')
        .where('companyId', isEqualTo: companyId)
        .where('isActive', isEqualTo: true) // Per requirement for "active"
        .count()
        .get();
    totalOpportunities.value = opportunitiesSnapshot.count ?? 0;

    // 2. Fetch total applications count
    final applicationsSnapshot = await _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: companyId)
        .count()
        .get();
    totalApplications.value = applicationsSnapshot.count ?? 0;

    // 3. Fetch current students (Accepted applications) count
    final acceptedSnapshot = await _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: companyId)
        .where('status', isEqualTo: 'Accepted')
        .count()
        .get();
    currentStudents.value = acceptedSnapshot.count ?? 0;
  }

  /// Fetches recent applicants and cross-references their details from the 'StudentModel' collection.
  Future<void> _fetchRecentApplicants(String companyId) async {
    final applicationsSnapshot = await _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: companyId)
        .orderBy('appliedAt', descending: true)
        .limit(5) // Get 5 most recent applicants
        .get();

    if (applicationsSnapshot.docs.isEmpty) {
      recentApplicants.clear();
      return;
    }

    final studentIds = applicationsSnapshot.docs
        .map((doc) => doc.data()['studentId'] as String)
        .where((id) => id.isNotEmpty)
        .toList();

    if (studentIds.isEmpty) return;

    // Fetch all student details in a single 'in' query for great efficiency.
    final studentsSnapshot = await _firestore
        .collection('Students')
        .where(FieldPath.documentId, whereIn: studentIds)
        .get();

    final studentDetailsMap = { for (var doc in studentsSnapshot.docs) doc.id: doc.data() };
    
    final List<ApplicantInfo> applicants = [];
    for (var appDoc in applicationsSnapshot.docs) {
      final studentId = appDoc.data()['studentId'];
      final studentData = studentDetailsMap[studentId];

      if (studentData != null) {
        final fullName = studentData['name'] ?? "Unnamed Student";
        applicants.add(ApplicantInfo(
          name: fullName.isNotEmpty ? fullName : "Unnamed Student",
          major: studentData['major'] ?? 'N/A',
          gpa: (studentData['gpa'] as num?)?.toDouble() ?? 0.0,
        ));
      }
    }
    recentApplicants.assignAll(applicants);
  }
}