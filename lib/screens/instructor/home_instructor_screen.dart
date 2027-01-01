import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../models/instructor_model.dart';
import '../../../instructor_students_screen.dart';

// =============================================================================
// GetX Controller for Instructor Home
// =============================================================================
class InstructorHomeController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final isLoading = true.obs;
  final instructor = Rxn<InstructorModel>();

  @override
  void onInit() {
    super.onInit();
    fetchInstructorData();
  }

  Future<void> fetchInstructorData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    try {
      // Fetch matching document from the InstructorModel collection
      var doc = await _firestore.collection('Instructors').doc(uid).get();
      if (!doc.exists) doc = await _firestore.collection('InstructorModel').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        instructor.value = InstructorModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      Get.snackbar(
        "Error".tr,
        "Failed to load profile data: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void logout() async {
    await _auth.signOut();
    Get.offAllNamed('/welcome');
  }
}

// =============================================================================
// Instructor Home View
// =============================================================================
class HomeInstructorScreen extends StatelessWidget {
  const HomeInstructorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorHomeController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Academic Supervision'.tr),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.logout_outlined, color: theme.colorScheme.primary),
            onPressed: controller.logout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(
              child: CircularProgressIndicator(color: theme.colorScheme.primary),
            );
          }

          final currentInstructor = controller.instructor.value;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Greeting Header using fetched database model
                Text(
                  currentInstructor != null
                      ? "Welcome, Dr. ${currentInstructor.name} 👨‍🏫"
                      : "Instructor Dashboard 👨‍🏫",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Manage and track your assigned students.",
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 32),

                // Section Title
                Text(
                  "My Assigned Students",
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: () => Get.to(() => const InstructorStudentsScreen()),
                      icon: const Icon(Icons.people_outline),
                      label: Text('students'.tr),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}