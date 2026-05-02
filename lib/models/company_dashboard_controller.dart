import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/company_model.dart';
import '../../models/application_model.dart';

class CompanyDashboardController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State Variables
  final Rx<CompanyModel?> currentCompany = Rx<CompanyModel?>(null);
  final RxInt activeOpportunities = 0.obs;
  final RxInt totalApplications = 0.obs;
  final RxInt pendingReviews = 0.obs;
  final RxList<ApplicationModel> recentApplications = <ApplicationModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeDashboard();
  }

  void _initializeDashboard() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    // 1. Fetch Company Data (Real-time Stream)
    _firestore.collection('CompanyModel').doc(uid).snapshots().listen((doc) {
      if (doc.exists && doc.data() != null) {
        currentCompany.value = CompanyModel.fromMap(doc.data()!, doc.id);
      }
      isLoading.value = false;
    });

    // 2. Stream Active Opportunities
    _firestore.collection('Opportunities')
        .where('companyId', isEqualTo: uid)
        // Note: Make sure 'isActive' index is set up in Firestore if querying by it directly.
        .snapshots()
        .listen((snapshot) {
      activeOpportunities.value = snapshot.docs.length;
    });

    // 3. Stream Applications for Live Stats and Recent List
    _firestore.collection('Applications')
        .where('companyId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      totalApplications.value = snapshot.docs.length;
      
      int pendingCount = 0;
      List<ApplicationModel> recentList = [];
      
      for (var doc in snapshot.docs) {
        final app = ApplicationModel.fromMap(doc.data(), doc.id);
        // Check for both English and Arabic statuses
        if (app.status == 'Pending' || app.status == 'قيد المراجعة') {
          pendingCount++;
        }
        recentList.add(app);
      }
      
      pendingReviews.value = pendingCount;
      
      // Sort for recent applications showing newest first
      recentList.sort((a, b) => b.appliedDate.compareTo(a.appliedDate));
      recentApplications.assignAll(recentList.take(5).toList());
    });
  }
  
  Future<void> logout() async {
    await _auth.signOut();
    Get.deleteAll(force: true); // Prevent GetX memory leak
    Get.offAllNamed('/welcome');
  }
}