import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/opportunity_model.dart';
import 'add_opportunity_screen.dart';

// =============================================================================
// GetX Controller for Company Home
// =============================================================================
class CompanyHomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final myOpportunities = <OpportunityModel>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyOpportunities();
  }

  void fetchMyOpportunities() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    // Fetch real-time data filtered by company ID
    _firestore
        .collection('Opportunities')
        .where('companyId', isEqualTo: uid)
        .snapshots()
        .listen(
      (snapshot) {
        myOpportunities.value = snapshot.docs
            .map((doc) => OpportunityModel.fromMap(doc.data(), doc.id))
            .toList();
        isLoading.value = false;
      },
      onError: (e) {
        isLoading.value = false;
        Get.snackbar("Error", "Failed to load your opportunities: $e");
      },
    );
  }
}

// =============================================================================
// Company Home View
// =============================================================================
class HomeCompanyScreen extends StatelessWidget {
  const HomeCompanyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CompanyHomeController());
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const AddOpportunityScreen()),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // Pill Shape
        ),
        icon: const Icon(Icons.add),
        label: const Text("Add Opportunity", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              // Greeting Header
              Text(
                "Company Dashboard 🏢",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Manage your posted opportunities.",
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // Section Title
              Text(
                "My Opportunities",
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Opportunities List
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: theme.colorScheme.primary,
                      ),
                    );
                  }

                  if (controller.myOpportunities.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            "You haven't posted any opportunities yet.",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: controller.myOpportunities.length,
                    itemBuilder: (context, index) {
                      final opp = controller.myOpportunities[index];
                      return _buildCompanyOpportunityCard(opp, theme);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyOpportunityCard(OpportunityModel opp, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(opp.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(opp.location, style: TextStyle(color: Colors.grey[600])),
        trailing: Switch(
          value: opp.isActive,
          onChanged: (val) async {
            try {
              await FirebaseFirestore.instance
                  .collection('Opportunities')
                  .doc(opp.id)
                  .update({'isActive': val});
            } catch (e) {
              Get.snackbar('Error', 'Failed to update opportunity: $e',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.redAccent,
                  colorText: Colors.white);
            }
          },
          activeColor: theme.colorScheme.primary,
        ),
      ),
    );
  }
}