import 'company_home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import 'add_opportunity_screen.dart';

class CompanyHomeScreen extends StatelessWidget {
  const CompanyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CompanyHomeController());
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('home'.tr),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Color(0xFF2196F3)),
            onPressed: settingsController.toggleLocale,
          ),
          Obx(() => IconButton(
            icon: Icon(
              settingsController.isDarkMode.value ? Icons.light_mode : Icons.dark_mode,
              color: const Color(0xFF2196F3),
            ),
            onPressed: settingsController.toggleTheme,
          )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${'welcome_back'.tr} ${controller.companyName.value.isNotEmpty ? controller.companyName.value : ''}'.trim(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onBackground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'dashboard_overview'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Get.to(() => const AddOpportunityScreen()),
                icon: const Icon(Icons.add),
                label: Text(
                  'post_new_opportunity'.tr,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'overview'.tr,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _buildSummaryCard(
                theme: theme,
                title: 'active_opportunities'.tr,
                count: controller.totalActiveOpportunities.value,
                icon: Icons.work_outline,
                color: const Color(0xFF2196F3),
              ),
              const SizedBox(height: 16),
              _buildSummaryCard(
                theme: theme,
                title: 'pending_applicants'.tr,
                count: controller.totalPendingApplicants.value,
                icon: Icons.pending_actions,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              _buildSummaryCard(
                theme: theme,
                title: 'current_students'.tr,
                count: controller.totalCurrentStudents.value,
                icon: Icons.people_outline,
                color: Colors.green,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSummaryCard({
    required ThemeData theme,
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 32, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  count.toString(),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onBackground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}