import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/opportunity_model.dart';

class AddOpportunityController extends GetxController {
  final formKey = GlobalKey<FormState>();

  // Text Controllers
  final titleController = TextEditingController();
  final locationController = TextEditingController();
  final durationController = TextEditingController();
  final salaryController = TextEditingController();
  final descriptionController = TextEditingController();
  final requirementsController = TextEditingController();

  // Dropdown Selections
  final selectedRegion = Rxn<String>();
  final selectedMajor = Rxn<String>();
  final selectedType = Rxn<String>();

  // State Flags
  final isLoading = true.obs;
  final isSaving = false.obs;

  // Company Data
  String companyId = '';
  String companyName = '';

  // Standardized List Options
  final List<String> saudiRegions = ['Riyadh', 'Makkah', 'Eastern', 'Asir', 'Madinah', 'Tabuk', 'Qassim', 'Hail', 'Jazan', 'Najran', 'Al Baha', 'Northern Borders', 'Al Jouf'];
  final List<String> majors = ['Computer Science & IT', 'Business & Administration', 'Engineering & Architecture', 'Health Sciences', 'Humanities & Arts', 'Sciences'];
  final List<String> types = ['Summer Internship', 'Cooperative Training'];

  @override
  void onInit() {
    super.onInit();
    _fetchCompanyData();
  }

  @override
  void onClose() {
    titleController.dispose();
    locationController.dispose();
    durationController.dispose();
    salaryController.dispose();
    descriptionController.dispose();
    requirementsController.dispose();
    super.onClose();
  }

  Future<void> _fetchCompanyData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated');
      
      companyId = user.uid;

      var doc = await FirebaseFirestore.instance.collection('Companies').doc(companyId).get();
      if (!doc.exists) doc = await FirebaseFirestore.instance.collection('CompanyModel').doc(companyId).get();
      if (!doc.exists) doc = await FirebaseFirestore.instance.collection('companies').doc(companyId).get();
      if (doc.exists && doc.data() != null) {
        companyName = doc.data()!['name'] ?? 'Unknown Company';
        final city = doc.data()!['city'] ?? '';
        
        locationController.text = city;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch company data.', backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveOpportunity() async {
    if (!formKey.currentState!.validate()) return;

    isSaving.value = true;
    try {
      final docRef = FirebaseFirestore.instance.collection('Opportunities').doc();
      
      final newOpp = OpportunityModel(
        id: docRef.id,
        title: titleController.text.trim(),
        companyId: companyId,
        companyName: companyName,
        location: locationController.text.trim(),
        region: selectedRegion.value!,
        type: selectedType.value!,
        duration: durationController.text.trim(),
        salary: salaryController.text.trim(),
        major: selectedMajor.value!,
        description: descriptionController.text.trim(),
        requirements: requirementsController.text.trim(),
        createdAt: DateTime.now(),
        isActive: true,
      );

      await docRef.set(newOpp.toMap());

      Get.back(); // Navigate back to Dashboard
      Get.snackbar('Success', 'Opportunity published successfully!', backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to publish opportunity: $e', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSaving.value = false;
    }
  }
}