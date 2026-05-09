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
  
  final completedInterns = 0.obs;
  final currentInterns = 0.obs;
  final pendingReviews = 0.obs;
  final postedOpportunities = 0.obs;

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
      ]);

    } catch (e) {
      Get.snackbar("error".tr, "Failed to load dashboard data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchStatistics(String companyId) async {
    // a) completedInterns
    final completedSnapshot = await _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: companyId)
        .where('status', whereIn: ['Completed', 'Reviewed'])
        .count()
        .get();
    completedInterns.value = completedSnapshot.count ?? 0;

    // b) currentInterns
    final acceptedSnapshot = await _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: companyId)
        .where('status', whereIn: ['Accepted', 'مقبول'])
        .count()
        .get();
    currentInterns.value = acceptedSnapshot.count ?? 0;

    // c) pendingReviews
    final pendingSnapshot = await _firestore
        .collection('Applications')
        .where('companyId', isEqualTo: companyId)
        .where('status', whereIn: ['Pending', 'قيد المراجعة'])
        .count()
        .get();
    pendingReviews.value = pendingSnapshot.count ?? 0;

    // d) postedOpportunities
    final opportunitiesSnapshot = await _firestore
        .collection('Opportunities')
        .where('companyId', isEqualTo: companyId)
        .count()
        .get();
    postedOpportunities.value = opportunitiesSnapshot.count ?? 0;
  }
}