import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/application_model.dart';
import 'package:edubridge/controllers/applications_controller.dart';
import 'package:edubridge/screens/notifications_screen.dart';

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
        actions: const [
          NotificationBell(),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Top Section: Filter Chips
          _buildFilterTabs(theme, controller),
          const SizedBox(height: 24),
          
          // Instructor Requests Section
          _buildInstructorRequestsSection(theme, controller),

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

  Widget _buildInstructorRequestsSection(ThemeData theme, ApplicationsController controller) {
    return Obx(() {
      if (controller.pendingInstructorRequests.isEmpty) return const SizedBox.shrink();
      
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: controller.pendingInstructorRequests.map((req) {
          final String instructorName = req['instructorName'] ?? 'Instructor';
          final String requestId = req['id'] ?? '';
          final String instructorId = req['instructorId'] ?? '';

          return Card(
            margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            color: const Color(0xFF2196F3).withOpacity(0.05),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: const Color(0xFF2196F3).withOpacity(0.3)),
            ),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_add_alt_1_outlined, color: Color(0xFF2196F3)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${'instructor_request'.tr} ($instructorName)',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => controller.declineInstructorRequest(requestId),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                          child: Text('decline'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => controller.acceptInstructorRequest(requestId, instructorId),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2196F3), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 0),
                          child: Text('accept'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  /// Builds the individual card for an application in the list.
  Widget _buildApplicationCard(ApplicationModel application, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              application.opportunityTitle ?? 'Opportunity',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text('${'status'.tr}: ${application.status.tr}'),
            
            // زر تقييم الشركة يظهر عند اكتمال التدريب
            if (application.status == 'Completed') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showRatingDialog(application, theme),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text('rate_company'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
            
            // يتغير الزر ليوضح بأنه تم التقييم مسبقاً
            if (application.status == 'Reviewed') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text('reviewed'.tr, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRatingDialog(ApplicationModel application, ThemeData theme) {
    final ApplicationsController controller = Get.find();
    double rating = 5.0;
    String comment = '';

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('rate_company'.tr, textAlign: TextAlign.center),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 32,
                      ),
                      onPressed: () {
                        setState(() {
                          rating = index + 1.0;
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (val) => comment = val,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'write_review'.tr,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: theme.cardColor,
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () {
              controller.submitReview(rating: rating, comment: comment, application: application);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: Text('submit'.tr),
          ),
        ],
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
              _buildFilterCard('All', 'tab_all'.tr, Icons.apps_outlined, const Color(0xFF2196F3), theme, controller),
              const SizedBox(width: 12),
              _buildFilterCard('In Review', 'tab_in_review'.tr, Icons.hourglass_top_outlined, Colors.orange, theme, controller),
              const SizedBox(width: 12),
              _buildFilterCard('Accepted', 'tab_accepted'.tr, Icons.check_circle_outline, Colors.green, theme, controller),
              const SizedBox(width: 12),
              _buildFilterCard('Completed', 'completed_tab'.tr, Icons.done_all_outlined, Colors.purple, theme, controller),
              const SizedBox(width: 12),
              _buildFilterCard('Rejected', 'tab_rejected'.tr, Icons.cancel_outlined, Colors.red, theme, controller),
            ],
          )),
    );
  }

  Widget _buildFilterCard(String filterKey, String title, IconData icon, Color activeColor, ThemeData theme, ApplicationsController controller) {
    final isSelected = controller.selectedFilter.value == filterKey;
    
    int count = 0;
    
    if (filterKey == 'All') {
      count = controller.allCount;
    } else if (filterKey == 'In Review') {
      count = controller.inReviewCount;
    } else if (filterKey == 'Accepted') {
      count = controller.acceptedCount;
    } else if (filterKey == 'Completed') {
      count = controller.completedCount;
    } else { // Rejected
      count = controller.rejectedCount;
    }

    return _FilterCardItem(
      filterKey: filterKey,
      title: title,
      icon: icon,
      count: count,
      isSelected: isSelected,
      activeColor: activeColor,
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
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterCardItem({
    required this.filterKey,
    required this.title,
    required this.icon,
    required this.count,
    required this.isSelected,
    required this.activeColor,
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
    
    final isActive = widget.isSelected;
    final activeColor = widget.activeColor;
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
              color: isActive ? activeColor.withOpacity(0.2) : theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isActive ? activeColor : theme.dividerColor.withOpacity(0.1),
                width: isActive ? 1.5 : 1.0,
              ),
              boxShadow: isActive
                  ? []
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
                    iconTheme: IconThemeData(color: isActive ? activeColor : inactiveTextColor),
                  ),
                  child: Icon(widget.icon, size: 24),
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: theme.textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isActive ? activeColor : theme.colorScheme.onSurface,
                  ),
                  child: Text(widget.count.toString()),
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: isActive ? activeColor : inactiveTextColor,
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