import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/opportunity_model.dart';
import 'package:edubridge/controllers/applications_controller.dart';

class OpportunityDetailsScreen extends StatelessWidget {
  // Correct: Initialize controller as a class member to prevent re-creation on build.
  // This also removes the 'const' from the constructor.
  OpportunityDetailsScreen({super.key});

  final ApplicationsController applicationsController = Get.put(ApplicationsController());

  @override
  Widget build(BuildContext context) {
    final OpportunityModel opportunity = Get.arguments;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('opportunity_details'.tr),
        centerTitle: true,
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
          Text(
            "Company Name Placeholder", // Placeholder
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChips(ThemeData theme, OpportunityModel opportunity) {
    return Center(
      child: Wrap(
        spacing: 12.0,
        runSpacing: 12.0,
        alignment: WrapAlignment.center,
        children: [
          _buildInfoChip(theme, Icons.location_on_outlined, opportunity.location),
          _buildInfoChip(theme, Icons.work_outline, "Summer Internship"), // Placeholder
          _buildInfoChip(theme, Icons.timer_outlined, "3 months"), // Placeholder
          _buildInfoChip(theme, Icons.attach_money_outlined, "6,000 SAR"), // Placeholder
          _buildInfoChip(theme, Icons.school_outlined, "Computer Science"), // Placeholder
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
            companyId: 'placeholder_company_id', // Note: Add companyId to OpportunityModel to pass real ID
            opportunityTitle: opportunity.title,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2196F3),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text('apply_now'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}