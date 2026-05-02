import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../models/company_model.dart';

class CompanyProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reactive State
  final Rx<CompanyModel?> company = Rx<CompanyModel?>(null);
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCompanyProfile();
  }

  Future<void> fetchCompanyProfile() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) {
        isLoading.value = false;
        return;
      }

      // Fetching strictly from 'Companies' collection as requested
      final doc = await _firestore.collection('Companies').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        company.value = CompanyModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load company profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    Get.offAllNamed('/welcome');
  }
}