import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../models/company_model.dart';

class CompanyDetailsController extends GetxController {
  final String companyId;
  CompanyDetailsController({required this.companyId});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<CompanyModel?> company = Rx<CompanyModel?>(null);
  final RxList<Map<String, dynamic>> reviews = <Map<String, dynamic>>[].obs;

  final isLoading = true.obs;
  final averageRating = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCompanyDetails();
  }

  Future<void> fetchCompanyDetails() async {
    try {
      isLoading.value = true;
      
      // 1. Fetch Company Data
      var doc = await _firestore.collection('Companies').doc(companyId).get();
      if (!doc.exists) {
        doc = await _firestore.collection('CompanyModel').doc(companyId).get();
      }
      if (doc.exists) {
        company.value = CompanyModel.fromMap(doc.data()!, doc.id);
      }

      // 2. Fetch Reviews from 'Reviews' collection
      final reviewsSnapshot = await _firestore
          .collection('Reviews')
          .where('companyId', isEqualTo: companyId)
          .get();

      double totalRating = 0.0;
      final List<Map<String, dynamic>> loadedReviews = [];
      
      for (var r in reviewsSnapshot.docs) {
        final data = r.data();
        loadedReviews.add(data);
        totalRating += (data['rating'] ?? 0.0).toDouble();
      }

      reviews.assignAll(loadedReviews);
      if (loadedReviews.isNotEmpty) {
        averageRating.value = totalRating / loadedReviews.length;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load company details: $e');
    } finally {
      isLoading.value = false;
    }
  }
}