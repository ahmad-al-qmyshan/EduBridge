import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/opportunity_model.dart';

class PostedOpportunitiesController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State
  final RxList<OpportunityModel> postedOpportunities = <OpportunityModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToPostedOpportunities();
  }

  void _listenToPostedOpportunities() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    // Stream strictly filtered by the logged-in company's ID
    _firestore
        .collection('Opportunities')
        .where('companyId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      
      final opportunities = snapshot.docs
          .map((doc) => OpportunityModel.fromMap(doc.data(), doc.id))
          .toList();

      // Sort locally to ensure newest appear first without requiring a composite index in Firestore initially
      opportunities.sort((a, b) {
        final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });

      postedOpportunities.assignAll(opportunities);
      isLoading.value = false;
    }, onError: (e) {
      print("Error fetching posted opportunities: $e");
      isLoading.value = false;
    });
  }
}