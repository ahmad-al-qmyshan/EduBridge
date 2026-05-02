import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class CompanyHomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State Variables
  final RxString companyName = ''.obs;
  final RxInt totalActiveOpportunities = 0.obs;
  final RxInt totalPendingApplicants = 0.obs;
  final RxInt totalCurrentStudents = 0.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToDashboardData();
  }

  void _listenToDashboardData() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    try {
      // Company Profile Stream for Name
      _firestore.collection('Companies').doc(uid).snapshots().listen((doc) {
        if (doc.exists && doc.data() != null) {
          companyName.value = doc.data()!['name'] ?? '';
        }
      }, onError: (e) => print("Error fetching company info: $e"));

      // Active Opportunities Stream
      _firestore.collection('Opportunities')
          .where('companyId', isEqualTo: uid)
          .where('isActive', isEqualTo: true)
          .snapshots()
          .listen((snapshot) {
        totalActiveOpportunities.value = snapshot.docs.length;
      }, onError: (e) => print("Error fetching opportunities: $e"));

      // Applications Stream for Pending & Accepted
      _firestore.collection('Applications')
          .where('companyId', isEqualTo: uid)
          .snapshots()
          .listen((snapshot) {
        int pendingCount = 0;
        int acceptedCount = 0;

        for (var doc in snapshot.docs) {
          final status = doc.data()['status'] as String?;
          if (status == 'Pending' || status == 'قيد المراجعة') pendingCount++;
          else if (status == 'Accepted' || status == 'مقبول') acceptedCount++;
        }

        totalPendingApplicants.value = pendingCount;
        totalCurrentStudents.value = acceptedCount;
        isLoading.value = false;
      }, onError: (e) {
        print("Error fetching applications: $e");
        isLoading.value = false;
      });
    } catch (e) {
      print("Dashboard Stream Error: $e");
      isLoading.value = false;
    }
  }
}