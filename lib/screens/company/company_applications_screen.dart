import 'package:edubridge/company_applications_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/application_model.dart';
import 'applicant_card.dart';

class CompanyApplicationsScreen extends StatelessWidget {
  const CompanyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CompanyApplicationsController());
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Applications'),
          centerTitle: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
        ),
        body: Builder(
          builder: (context) {
            final tabController = DefaultTabController.of(context);
            return Column(
              children: [
                const SizedBox(height: 16),
                _buildFilterTabs(theme, controller, tabController),
                const SizedBox(height: 24),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildTabContent(theme, controller, isPending: true),
                      _buildTabContent(theme, controller, isAccepted: true),
                      _buildTabContent(theme, controller, isRejected: true),
                    ],
                  ),
                ),
              ],
            );
          }
        ),
      ),
    );
  }

  Widget _buildTabContent(ThemeData theme, CompanyApplicationsController controller, {bool isPending = false, bool isAccepted = false, bool isRejected = false}) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
      }

      List<ApplicationModel> listToDisplay = [];
      if (isPending) listToDisplay = controller.pendingApplications;
      if (isAccepted) listToDisplay = controller.acceptedApplications;
      if (isRejected) listToDisplay = controller.rejectedApplications;

      if (listToDisplay.isEmpty) {
        return _buildEmptyState(theme, isPending ? 'No pending applications.' : (isAccepted ? 'No accepted students yet.' : 'No rejected applications.'));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(20.0),
        itemCount: listToDisplay.length,
        itemBuilder: (context, index) {
          final app = listToDisplay[index];
          
          return Obx(() {
            final studentData = controller.studentDetails[app.studentId];
            final String? major = studentData?['major']?.toString();
            final double? gpa = (studentData?['gpa'] as num?)?.toDouble();

            return ApplicantCard(
              application: app,
              controller: controller,
              major: major,
              gpa: gpa,
              isPendingTab: isPending,
              isAcceptedTab: isAccepted,
            );
          });
        },
      );
    });
  }

  Widget _buildEmptyState(ThemeData theme, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(ThemeData theme, CompanyApplicationsController controller, TabController tabController) {
    return SizedBox(
      height: 125,
      child: AnimatedBuilder(
        animation: tabController,
        builder: (context, _) {
          return ListView(
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            scrollDirection: Axis.horizontal,
            children: [
              _buildFilterCard(0, 'tab_in_review'.tr, Icons.hourglass_top_outlined, Colors.orange, theme, controller, tabController),
              const SizedBox(width: 12),
              _buildFilterCard(1, 'tab_accepted'.tr, Icons.check_circle_outline, Colors.green, theme, controller, tabController),
              const SizedBox(width: 12),
              _buildFilterCard(2, 'tab_rejected'.tr, Icons.cancel_outlined, Colors.red, theme, controller, tabController),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterCard(int tabIndex, String title, IconData icon, Color activeColor, ThemeData theme, CompanyApplicationsController controller, TabController tabController) {
    final isSelected = tabController.index == tabIndex;

    return Obx(() {
      int count = 0;
      if (tabIndex == 0) count = controller.pendingApplications.length;
      else if (tabIndex == 1) count = controller.acceptedApplications.length;
      else if (tabIndex == 2) count = controller.rejectedApplications.length;

      return _FilterCardItem(
        title: title,
        icon: icon,
        count: count,
        isSelected: isSelected,
        activeColor: activeColor,
        onTap: () => tabController.animateTo(tabIndex),
      );
    });
  }
}

class _FilterCardItem extends StatefulWidget {
  final String title;
  final IconData icon;
  final int count;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterCardItem({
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