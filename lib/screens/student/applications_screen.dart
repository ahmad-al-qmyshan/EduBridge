import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/application_model.dart';
import 'package:edubridge/controllers/applications_controller.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ApplicationsController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('applications'.tr),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Top Section: Filter Chips
          _buildFilterTabs(theme, controller),
          const SizedBox(height: 24),
          
          // Body Section: List or Empty State
          Expanded(
            child: Obx(() {
              if (controller.pendingApplications.isEmpty) {
                return _buildEmptyState(theme);
              }
              
              // Bind to the new reactive list
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.pendingApplications.length,
                itemBuilder: (context, index) {
                  return _buildApplicationCard(controller.pendingApplications[index], theme);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Helper method to localize the application status from the database.
  String _localizeStatus(String status) {
    // Maps the English status from Firestore to the Arabic equivalent for the UI.
    switch (status) {
      case 'Pending':
        return 'قيد المراجعة';
      case 'Accepted':
        return 'مقبول';
      case 'Rejected':
        return 'مرفوض';
      default:
        // Fallback to the original status if it's not one of the above.
        return status;
    }
  }

  /// Builds the individual card for an application in the list.
  Widget _buildApplicationCard(ApplicationModel app, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          app.opportunityTitle ?? 'Opportunity',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('الحالة: ${_localizeStatus(app.status)}'),
      ),
    );
  }

  Widget _buildFilterTabs(ThemeData theme, ApplicationsController controller) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          // Titles are static, counts will be reactive.
          final tabTitles = [
            'tab_all'.tr,
            'tab_submitted'.tr,
            'tab_in_review'.tr,
            'tab_accepted'.tr,
            'tab_rejected'.tr,
          ];

          return Obx(() {
            final isSelected = controller.selectedTabIndex.value == index;

            return GestureDetector(
              onTap: () => controller.changeTab(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? theme.colorScheme.primary : theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? theme.colorScheme.primary : theme.dividerColor.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tabTitles[index],
                      style: TextStyle(
                        color: isSelected ? Colors.white : theme.colorScheme.onBackground,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Obx(() {
                        int count;
                        switch (index) {
                          case 0: count = controller.allCount; break;
                          case 1: count = controller.submittedCount; break;
                          case 2: count = controller.inReviewCount; break;
                          case 3: count = controller.acceptedCount; break;
                          case 4: count = controller.rejectedCount; break;
                          default: count = 0;
                        }
                        return Text(
                          '$count',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : theme.colorScheme.onBackground,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 100,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'no_applications_yet'.tr,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'start_applying_desc'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 48), // Padding from bottom nav
          ],
        ),
      ),
    );
  }
}