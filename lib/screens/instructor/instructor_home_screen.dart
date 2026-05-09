import 'package:edubridge/instructor_home_controller.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import 'instructor_student_details_screen.dart';
import '../../instructor_wrapper_controller.dart';
import 'instructor_students_controller.dart';

class InstructorHomeScreen extends StatelessWidget {
  const InstructorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorHomeController());
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF2196F3);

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
          return const Center(child: CircularProgressIndicator(color: primaryColor));
        }

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Stats Section
              _buildStatCard(
                theme: theme,
                title: 'total_students'.tr,
                count: controller.totalStudents.toString(),
                icon: Icons.people_outline,
                primaryColor: primaryColor,
                onTap: () => _navigateToStudentsTab('All'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      theme: theme,
                      title: 'accepted'.tr,
                      count: controller.acceptedStudentsCount.toString(),
                      icon: Icons.check_circle_outline,
                      primaryColor: Colors.green,
                      onTap: () => _navigateToStudentsTab('Accepted'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      theme: theme,
                      title: 'completed_tab'.tr,
                      count: controller.completedStudentsCount.toString(),
                      icon: Icons.task_alt_outlined,
                      primaryColor: Colors.purple,
                      onTap: () => _navigateToStudentsTab('Completed'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // 2. Student List Title
              Text(
                'assigned_students'.tr,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // 3. Student List
              Expanded(
                child: controller.assignedStudents.isEmpty
                    ? Center(
                        child: Text(
                          'no_students_found'.tr,
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: controller.assignedStudents.length,
                        itemBuilder: (context, index) {
                          final student = controller.assignedStudents[index];
                          return Card(
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
                            ),
                            color: theme.cardColor,
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: CircleAvatar(
                                backgroundColor: primaryColor.withOpacity(0.1),
                                child: const Icon(Icons.person_outline, color: primaryColor),
                              ),
                              title: Text(student.fullName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  '${student.major.isNotEmpty ? student.major : 'not_specified'.tr} • GPA: ${student.gpa}',
                                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                                ),
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: primaryColor),
                              onTap: () {
                                Get.to(() => InstructorStudentDetailsScreen(student: student));
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _navigateToStudentsTab(String filter) {
    if (Get.isRegistered<InstructorWrapperController>()) {
      Get.find<InstructorWrapperController>().changePage(1);
    }
    if (Get.isRegistered<InstructorStudentsController>()) {
      Get.find<InstructorStudentsController>().changeFilter(filter);
    }
  }

  Widget _buildStatCard({required ThemeData theme, required String title, required String count, required IconData icon, required Color primaryColor, required VoidCallback onTap}) {
    return Material(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: primaryColor, size: 28),
              const SizedBox(height: 12),
              Text(count, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(title, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
            ],
          ),
        ),
      ),
    );
  }
}