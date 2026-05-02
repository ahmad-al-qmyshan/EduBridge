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
              if (controller.filteredApplications.isEmpty) {
                return _buildEmptyState(theme);
              }
              
              // Bind to the new reactive list
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.filteredApplications.length,
                itemBuilder: (context, index) {
                  return _buildApplicationCard(controller.filteredApplications[index], theme);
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
      height: 115,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterCard('All', 'tab_all'.tr, Icons.apps_outlined, theme, controller),
          const SizedBox(width: 12),
          _buildFilterCard('In Review', 'tab_in_review'.tr, Icons.rate_review_outlined, theme, controller),
          const SizedBox(width: 12),
          _buildFilterCard('Accepted', 'tab_accepted'.tr, Icons.check_circle_outline, theme, controller),
          const SizedBox(width: 12),
          _buildFilterCard('Rejected', 'tab_rejected'.tr, Icons.cancel_outlined, theme, controller),
        ],
      ),
    );
  }

  Widget _buildFilterCard(String filterKey, String title, IconData icon, ThemeData theme, ApplicationsController controller) {
    return Obx(() {
      final isSelected = controller.selectedFilter.value == filterKey;
      
      int count = 0;
      Color primaryColor;
      
      if (filterKey == 'All') {
        count = controller.allCount;
        primaryColor = const Color(0xFF2196F3); // Vibrant Blue
      } else if (filterKey == 'In Review') {
        count = controller.inReviewCount;
        primaryColor = Colors.orange;
      } else if (filterKey == 'Accepted') {
        count = controller.acceptedCount;
        primaryColor = Colors.green;
      } else { // Rejected
        count = controller.rejectedCount;
        primaryColor = Colors.red;
      }

      return GestureDetector(
        onTap: () => controller.changeFilter(filterKey),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 105,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? primaryColor : theme.dividerColor.withOpacity(0.1),
            ),
            boxShadow: isSelected
                ? [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 24),
              Text(
                count.toString(),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                ),
              ),
              Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected ? Colors.white.withOpacity(0.9) : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    });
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