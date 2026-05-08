import 'package:edubridge/controllers/applications_controller.dart';
import 'package:edubridge/models/application_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' as intl;

class ApplicationsView extends GetView<ApplicationsController> {
  const ApplicationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('applications'.tr),
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: Column(
        children: [
          _buildFilterChips(context),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.filteredApplications.isEmpty) {
                return _buildEmptyState(context);
              }
              return RefreshIndicator(
                onRefresh: () => controller.fetchApplications(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.filteredApplications.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final application = controller.filteredApplications[index];
                    return _buildApplicationCard(context, application);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Obx(
        () => Row(
          children: [
            _buildChip(context, 'tab_all'.tr, 'All', controller.allCount),
            _buildChip(context, 'tab_in_review'.tr, 'In Review', controller.inReviewCount),
            _buildChip(context, 'tab_accepted'.tr, 'Accepted', controller.acceptedCount),
            _buildChip(context, 'tab_rejected'.tr, 'Rejected', controller.rejectedCount),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label, String filter, int count) {
    final theme = Theme.of(context);
    final bool isSelected = controller.selectedFilter.value == filter;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: FilterChip(
        label: Text('$label ($count)'),
        selected: isSelected,
        onSelected: (_) => controller.changeFilter(filter),
        backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        selectedColor: theme.colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.transparent : theme.dividerColor,
          ),
        ),
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, ApplicationModel application) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(application.status, theme);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              application.opportunityTitle ?? '',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${'applied'.tr}: ${intl.DateFormat.yMMMd(Get.locale.toString()).format(application.appliedDate)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${'status'.tr}:', style: theme.textTheme.bodyMedium),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    application.status.tr, // The fix is applied here
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status) {
      case 'Accepted': return Colors.green.shade400;
      case 'Rejected': return Colors.red.shade400;
      case 'Pending': return Colors.orange.shade400;
      default: return theme.colorScheme.onSurfaceVariant;
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_off_outlined, size: 64, color: theme.dividerColor),
            const SizedBox(height: 16),
            Text('no_applications_yet'.tr, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('start_applying_desc'.tr, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
