import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_student_controller.dart';
import '../controllers/settings_controller.dart';
import 'package:edubridge/screens/student/opportunity_details_screen.dart';
import 'package:edubridge/screens/student/applications_screen.dart';
import '../models/opportunity_model.dart';
import 'package:edubridge/screens/student/main_wrapper.dart';
import 'package:edubridge/controllers/applications_controller.dart';

class HomeStudentView extends GetView<HomeStudentController> {
  const HomeStudentView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
              '${'welcome_back'.tr} ${controller.student.value?.firstName ?? ''}',
            )),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              final settings = Get.find<SettingsController>();
              Get.bottomSheet(
                SafeArea(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    ListTile(leading: const Icon(Icons.brightness_6_outlined), title: Text('theme'.tr), onTap: settings.toggleTheme),
                    ListTile(leading: const Icon(Icons.language_outlined), title: Text('language'.tr), onTap: settings.toggleLocale),
                  ]),
                ),
                backgroundColor: theme.scaffoldBackgroundColor,
              );
            },
          ),
        ],
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: () => controller.fetchStudentData(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsSection(context),
                const SizedBox(height: 24),
                _buildFeaturedOpportunities(context),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Obx(() => _buildStatCard(
                context: context, 
                label: 'in_review'.tr,
                count: controller.inReviewCount.value.toString(),
                icon: Icons.rate_review_outlined, 
                color: Colors.orange.shade400,
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.orangeAccent.withOpacity(0.05) : Colors.orange.shade50,
                isHovered: controller.isInReviewHovered.value,
                onHover: (hovering) => controller.isInReviewHovered.value = hovering,
                onTap: () {
                  final appsController = Get.put(ApplicationsController());
                  appsController.changeFilter('In Review');
                  if (Get.isRegistered<MainWrapperController>()) {
                    Get.find<MainWrapperController>().changePage(2);
                  }
                },
              )),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(() => _buildStatCard(
                context: context, 
                label: 'accepted'.tr,
                count: controller.acceptedCount.value.toString(),
                icon: Icons.check_circle_outline, 
                color: Colors.green.shade400,
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.greenAccent.withOpacity(0.05) : Colors.green.shade50,
                isHovered: controller.isAcceptedHovered.value,
                onHover: (hovering) => controller.isAcceptedHovered.value = hovering,
                onTap: () {
                  final appsController = Get.put(ApplicationsController());
                  appsController.changeFilter('Accepted');
                  if (Get.isRegistered<MainWrapperController>()) {
                    Get.find<MainWrapperController>().changePage(2);
                  }
                },
              )),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(() => _buildStatCard(
                context: context, 
                label: 'tab_rejected'.tr,
                count: controller.rejectedCount.value.toString(),
                icon: Icons.cancel_outlined, 
                color: Colors.red.shade400,
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.redAccent.withOpacity(0.05) : Colors.red.shade50,
                isHovered: controller.isRejectedHovered.value,
                onHover: (hovering) => controller.isRejectedHovered.value = hovering,
                onTap: () {
                  final appsController = Get.put(ApplicationsController());
                  appsController.changeFilter('Rejected');
                  if (Get.isRegistered<MainWrapperController>()) {
                    Get.find<MainWrapperController>().changePage(2);
                  }
                },
              )),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required BuildContext context, required String label, required String count,
    required IconData icon, required Color color, required bool isHovered,
    required ValueChanged<bool> onHover, required VoidCallback onTap, Color? backgroundColor,
  }) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final scale = isHovered ? 1.03 : 1.0;

    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()..scale(scale),
          transformAlignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor ?? theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              if (isHovered)
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 12, spreadRadius: 1)
              else
                BoxShadow(color: theme.shadowColor.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4)),
            ],
            border: Border.all(color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(count, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: color)),
                  Icon(icon, color: color, size: 28),
                ],
              ),
              const SizedBox(height: 8),
              Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedOpportunities(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('featured_opportunities'.tr, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () {
                if (Get.isRegistered<MainWrapperController>()) {
                  Get.find<MainWrapperController>().changePage(1);
                }
              },
              child: Text('see_all'.tr),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.featuredOpportunities.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Text('no_opportunities'.tr, style: theme.textTheme.bodyMedium),
              ),
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.featuredOpportunities.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final opportunity = controller.featuredOpportunities[index];
              return _buildOpportunityCard(context, opportunity);
            },
          );
        }),
      ],
    );
  }

  Widget _buildOpportunityCard(BuildContext context, OpportunityModel opportunity) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.to(() => OpportunityDetailsScreen(opportunity: opportunity)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.surfaceVariant,
                    child: Text(opportunity.companyName.isNotEmpty ? opportunity.companyName.substring(0, 1) : '?'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(opportunity.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(opportunity.companyName, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8.0, runSpacing: 8.0,
                children: [
                  _buildTag(context, opportunity.salary != 'Not specified' ? 'stipend'.tr : 'unpaid'.tr, Icons.attach_money),
                  _buildTag(context, opportunity.type.tr, Icons.work_outline),
                  _buildTag(context, '${opportunity.duration} ${'months'.tr}', Icons.timer_outlined),
                  _buildTag(context, opportunity.location.tr, Icons.location_on_outlined),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ElevatedButton(
                  onPressed: () => Get.to(() => OpportunityDetailsScreen(opportunity: opportunity)),
                  child: Text('view_details'.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text, IconData icon) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}