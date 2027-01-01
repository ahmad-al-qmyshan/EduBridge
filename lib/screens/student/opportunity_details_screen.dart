import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/opportunity_model.dart';
import 'package:edubridge/controllers/applications_controller.dart';
import 'company_details_screen.dart';

class OpportunityDetailsScreen extends StatelessWidget {
  final OpportunityModel opportunity;

  const OpportunityDetailsScreen({super.key, required this.opportunity});

  @override

  Widget build(BuildContext context) {
    final ApplicationsController applicationsController = Get.put(ApplicationsController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('opportunity_details'.tr),
        centerTitle: true,
        actions: [_buildFavoriteButton(opportunity)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section
            _buildHeader(theme, opportunity),
            const SizedBox(height: 24),

            // Info Section
            _buildInfoChips(theme, opportunity),
            const SizedBox(height: 16),

            // Divider
            const Divider(height: 32),

            // Description Section
            _buildSectionTitle(theme, 'description'.tr),
            const SizedBox(height: 8),
            Text(
              opportunity.description.isNotEmpty
                  ? opportunity.description
                  : "No description provided for this opportunity. Please contact the company for more details.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),

            // Divider
            const Divider(height: 32),

            // Requirements Section
            _buildSectionTitle(theme, 'requirements'.tr),
            const SizedBox(height: 8),
            Text(
              opportunity.requirements.isNotEmpty
                  ? opportunity.requirements
                  : "No specific requirements listed.",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                height: 1.6,
              ),
            ),
            const SizedBox(height: 80), // Space for the bottom button
          ],
        ),
      ),
      bottomNavigationBar: _buildApplyButton(theme, opportunity, applicationsController),
    );
  }

  Widget _buildFavoriteButton(OpportunityModel opportunity) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();
    final ref = FirebaseFirestore.instance
        .collection('Favorites')
        .doc('${user.uid}_${opportunity.id}');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        final saved = snapshot.data?.exists ?? false;
        return IconButton(
          tooltip: saved ? 'saved'.tr : 'save'.tr,
          icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
          onPressed: () async {
            try {
              if (saved) {
                await ref.delete();
              } else {
                await ref.set({
                  'id': ref.id,
                  'studentId': user.uid,
                  'companyId': opportunity.companyId,
                  'companyName': opportunity.companyName,
                  'companyLogo': '',
                  'opportunityId': opportunity.id,
                  'opportunityTitle': opportunity.title,
                  'createdAt': FieldValue.serverTimestamp(),
                });
              }
            } catch (e) {
              Get.snackbar('Error', 'Failed to update saved opportunity: $e',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.redAccent,
                  colorText: Colors.white);
            }
          },
        );
      },
    );
  }

  Widget _buildHeader(ThemeData theme, OpportunityModel opportunity) {
    return Center(
      child: Column(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: Color(0xFFF5F5F5),
            child: Icon(Icons.business, size: 40, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Text(
            opportunity.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              Get.to(() => CompanyDetailsScreen(companyId: opportunity.companyId));
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    opportunity.companyName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF6D28D9),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF6D28D9)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChips(ThemeData theme, OpportunityModel opportunity) {
    final String parsedDuration = opportunity.duration.isNotEmpty ? opportunity.duration : '24';
    final int durationValue = int.tryParse(parsedDuration) ?? 24;
    final String durationText = '$parsedDuration ${durationValue > 1 ? 'months'.tr : 'month_single'.tr}';

    return Center(
      child: Wrap(
        spacing: 12.0,
        runSpacing: 12.0,
        alignment: WrapAlignment.center,
        children: [
          _buildInfoChip(theme, Icons.location_on_outlined, opportunity.location),
          _buildInfoChip(theme, Icons.work_outline, opportunity.type.tr),
          _buildInfoChip(theme, Icons.timer_outlined, durationText),
          _buildInfoChip(theme, Icons.attach_money_outlined, opportunity.salary),
          _buildInfoChip(theme, Icons.school_outlined, opportunity.major.tr),
        ],
      ),
    );
  }

  Widget _buildInfoChip(ThemeData theme, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
    );
  }

  Widget _buildApplyButton(ThemeData theme, OpportunityModel opportunity, ApplicationsController controller) {
    return Container(
      padding: const EdgeInsets.all(16.0).copyWith(bottom: 24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          controller.submitApplication(
            opportunityId: opportunity.id,
            companyId: opportunity.companyId, 
            opportunityTitle: opportunity.title,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6D28D9),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text('apply_now'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}