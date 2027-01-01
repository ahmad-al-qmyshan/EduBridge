import 'package:edubridge/screens/instructor/instructor_student_details_screen.dart';
import 'package:edubridge/screens/instructor/instructor_students_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InstructorStudentsScreen extends StatelessWidget {
  const InstructorStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorStudentsController());
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF6D28D9);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('students'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStudentDialog(context, controller, theme),
        backgroundColor: primaryColor,
        icon: const Icon(Icons.person_add_alt_1_outlined, color: Colors.white),
        label: Text('add_student'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          _buildFilterChips(controller, theme),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: primaryColor));
              }

              if (controller.filteredStudents.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.group_off_outlined, size: 80, color: theme.dividerColor),
                      const SizedBox(height: 16),
                      Text(
                        'no_students_found'.tr,
                        style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.filteredStudents.length,
                itemBuilder: (context, index) {
                  final student = controller.filteredStudents[index];
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
                    ),
                    color: theme.cardColor,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: primaryColor.withOpacity(0.1),
                        child: const Icon(Icons.person_outline, color: primaryColor),
                      ),
                      title: Text(student.fullName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Text('${student.major.isNotEmpty ? student.major : 'not_specified'.tr} • ${'gpa'.tr}: ${student.gpa}', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_outlined, size: 16, color: primaryColor),
                      onTap: () {
                        Get.to(() => InstructorStudentDetailsScreen(student: student));
                      },
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(InstructorStudentsController controller, ThemeData theme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Obx(() => Row(
        children: [
          _buildFilterChip('All', 'tab_all'.tr, controller, theme),
          _buildFilterChip('Searching', 'searching'.tr, controller, theme),
          _buildFilterChip('Accepted', 'accepted'.tr, controller, theme),
          _buildFilterChip('Completed', 'completed_tab'.tr, controller, theme),
        ],
      )),
    );
  }

  Widget _buildFilterChip(String filterKey, String label, InstructorStudentsController controller, ThemeData theme) {
    final isSelected = controller.selectedFilter.value == filterKey;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => controller.changeFilter(filterKey),
        selectedColor: const Color(0xFF6D28D9),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : theme.colorScheme.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: isSelected ? Colors.transparent : theme.dividerColor.withOpacity(0.2)),
        ),
      ),
    );
  }

  void _showAddStudentDialog(BuildContext context, InstructorStudentsController controller, ThemeData theme) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: theme.scaffoldBackgroundColor,
        title: Text('add_student'.tr, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('enter_university_id'.tr, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextField(
              controller: controller.universityIdController,
              decoration: InputDecoration(
                hintText: 'e.g. 439000000',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.2))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6D28D9))),
                filled: true,
                fillColor: theme.cardColor,
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.universityIdController.clear();
              Get.back();
            },
            child: Text('cancel'.tr, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          Obx(() => ElevatedButton(
            onPressed: controller.isSendingRequest.value ? null : controller.sendConnectionRequest,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6D28D9), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: controller.isSendingRequest.value
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('send_request'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
          )),
        ],
      ),
    );
  }
}