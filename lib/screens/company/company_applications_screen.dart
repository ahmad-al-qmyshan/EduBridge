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

    return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text('applications_title'.tr, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6D28D9))),
          centerTitle: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
        ),
        body: Column(
          children: [
            _buildFilterChips(theme, controller),
            const SizedBox(height: 12),
            Expanded(
              child: _buildContent(theme, controller),
            ),
          ],
        ),
    );
  }

  Widget _buildContent(ThemeData theme, CompanyApplicationsController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator(color: Color(0xFF6D28D9)));
      }

      List<ApplicationModel> listToDisplay = [];
      String emptyMessage = '';
      bool isPending = false;
      bool isAccepted = false;

      if (controller.selectedStatusIndex.value == 0) {
        listToDisplay = controller.pendingApps;
        emptyMessage = 'no_pending_applications'.tr;
        isPending = true;
      } else if (controller.selectedStatusIndex.value == 1) {
        listToDisplay = controller.currentInterns;
        emptyMessage = 'no_students_found'.tr;
        isAccepted = true;
      } else {
        listToDisplay = controller.completedInterns;
        emptyMessage = 'no_applications_found'.tr;
      }

      if (listToDisplay.isEmpty) {
        return _buildEmptyState(theme, emptyMessage);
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

  Widget _buildFilterChips(ThemeData theme, CompanyApplicationsController controller) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Obx(() => Row(
        children: [
          _buildCustomChip(0, 'pending_reviews'.tr, Icons.hourglass_top_outlined, Colors.orange, theme, controller),
          const SizedBox(width: 12),
          _buildCustomChip(1, 'current_interns'.tr, Icons.person_outline, const Color(0xFF6D28D9), theme, controller),
          const SizedBox(width: 12),
          _buildCustomChip(2, 'completed_interns'.tr, Icons.workspace_premium_outlined, const Color(0xFF6D28D9), theme, controller),
        ],
      )),
    );
  }

  Widget _buildCustomChip(int index, String label, IconData icon, Color activeColor, ThemeData theme, CompanyApplicationsController controller) {
    final isSelected = controller.selectedStatusIndex.value == index;
    return GestureDetector(
      onTap: () => controller.changeTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.15) : theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : theme.dividerColor.withOpacity(0.2),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: isSelected ? activeColor : Colors.grey),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected ? activeColor : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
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
}