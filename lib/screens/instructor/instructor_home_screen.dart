import 'instructor_home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/student_model.dart';

class InstructorHomeScreen extends StatelessWidget {
  const InstructorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorHomeController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Assigned Students'),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
        }

        if (controller.assignedStudents.isEmpty) {
          return _buildEmptyState(theme);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20.0),
          itemCount: controller.assignedStudents.length,
          itemBuilder: (context, index) {
            final student = controller.assignedStudents[index];
            return _buildStudentCard(student, theme);
          },
        );
      }),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_off_outlined, size: 80, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text(
            "No students assigned to you yet.",
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(StudentModel student, ThemeData theme) {
    // Safely combine names or use fallback
    final name = student.firstName.isNotEmpty 
        ? '${student.firstName} ${student.lastName}'.trim() 
        : 'Unknown Student';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFF2196F3).withOpacity(0.1),
          child: const Icon(Icons.person_outline, color: Color(0xFF2196F3)),
        ),
        title: Text(
          name,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Using student.id as a fallback for university ID if a specific field doesn't exist yet
              _buildInfoRow(Icons.badge_outlined, "ID: ${student.id}", theme),
              const SizedBox(height: 6),
              _buildInfoRow(Icons.school_outlined, student.major.isNotEmpty ? student.major : 'Major not specified', theme),
              const SizedBox(height: 6),
              _buildInfoRow(Icons.bar_chart_outlined, "GPA: ${student.gpa.toStringAsFixed(2)}", theme),
            ],
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.chat_bubble_outline),
          color: const Color(0xFF2196F3),
          onPressed: () {
            // Future Action: Navigate to chat screen with this specific student
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}