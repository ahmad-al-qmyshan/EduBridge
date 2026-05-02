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
      height: 125,
      child: Obx(() => ListView(
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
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
          )),
    );
  }

  Widget _buildFilterCard(String filterKey, String title, IconData icon, ThemeData theme, ApplicationsController controller) {
    final isSelected = controller.selectedFilter.value == filterKey;
    
    int count = 0;
    
    if (filterKey == 'All') {
      count = controller.allCount;
    } else if (filterKey == 'In Review') {
      count = controller.inReviewCount;
    } else if (filterKey == 'Accepted') {
      count = controller.acceptedCount;
    } else { // Rejected
      count = controller.rejectedCount;
    }

    return _FilterCardItem(
      filterKey: filterKey,
      title: title,
      icon: icon,
      count: count,
      isSelected: isSelected,
      onTap: () => controller.changeFilter(filterKey),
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

class _FilterCardItem extends StatefulWidget {
  final String filterKey;
  final String title;
  final IconData icon;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterCardItem({
    required this.filterKey,
    required this.title,
    required this.icon,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_FilterCardItem> createState() => _FilterCardItemState();
}

class _FilterCardItemState extends State<_FilterCardItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF2196F3);
    
    final isActive = widget.isSelected;
    final scale = (isActive || _isHovered) ? 1.05 : 1.0;
    final inactiveTextColor = theme.textTheme.bodyMedium?.color ?? Colors.grey;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: 105,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isActive ? primaryColor : theme.cardColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isActive ? primaryColor : theme.dividerColor.withOpacity(0.1),
              ),
              boxShadow: isActive
                  ? [BoxShadow(color: primaryColor.withOpacity(0.4), blurRadius: 12, spreadRadius: 2, offset: const Offset(0, 4))]
                  : (_isHovered 
                      ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))] 
                      : [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedTheme(
                  data: theme.copyWith(
                    iconTheme: IconThemeData(color: isActive ? Colors.white : inactiveTextColor),
                  ),
                  child: Icon(widget.icon, size: 24),
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: theme.textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : theme.colorScheme.onSurface,
                  ),
                  child: Text(widget.count.toString()),
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: isActive ? Colors.white : inactiveTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: Text(widget.title),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}