import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../home_company_controller.dart';
import '../../models/main_wrapper_company_controller.dart';
import '../../company_applications_controller.dart';
import '../../controllers/settings_controller.dart';

class CompanyHomeScreen extends StatelessWidget {
  const CompanyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeCompanyController());
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('home'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language_outlined),
            onPressed: settingsController.toggleLocale,
          ),
          Obx(() => IconButton(
                icon: Icon(
                  settingsController.isDarkMode.value
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'dashboard_overview'.tr,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  _buildDashboardCard(
                    theme: theme,
                    title: 'pending_applicants'.tr,
                    count: controller.pendingReviews.value.toString(),
                    icon: Icons.hourglass_top_outlined,
                    color: Colors.orange,
                    onTap: () {
                      if (Get.isRegistered<CompanyApplicationsController>()) {
                        Get.find<CompanyApplicationsController>().changeTab(0);
                      }
                      Get.toNamed('/company_applications', arguments: 0);
                    },
                  ),
                  _buildDashboardCard(
                    theme: theme,
                    title: 'active_opportunities'.tr,
                    count: controller.postedOpportunities.value.toString(),
                    icon: Icons.work_outline,
                    color: const Color(0xFF2196F3),
                    onTap: () {
                      if (Get.isRegistered<MainWrapperCompanyController>()) {
                        Get.find<MainWrapperCompanyController>().changePage(1);
                      }
                    },
                  ),
                  _buildDashboardCard(
                    theme: theme,
                    title: 'accepted_students'.tr,
                    count: controller.currentInterns.value.toString(),
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                    onTap: () {
                      if (Get.isRegistered<CompanyApplicationsController>()) {
                        Get.find<CompanyApplicationsController>().changeTab(1);
                      }
                      Get.toNamed('/company_applications', arguments: 1);
                    },
                  ),
                  _buildDashboardCard(
                    theme: theme,
                    title: 'completed_students'.tr,
                    count: controller.completedInterns.value.toString(),
                    icon: Icons.task_alt_outlined,
                    color: Colors.purple,
                    onTap: () {
                      if (Get.isRegistered<CompanyApplicationsController>()) {
                        Get.find<CompanyApplicationsController>().changeTab(2);
                      }
                      Get.toNamed('/company_applications', arguments: 2);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDashboardCard({
    required ThemeData theme,
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 12),
              Text(
                count,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}