import 'package:edubridge/screens/instructor/instructor_student_details_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/student_model.dart';

class InstructorStudentDetailsScreen extends StatelessWidget {
  final StudentModel student;
  const InstructorStudentDetailsScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorStudentDetailsController(student: student));
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF2196F3);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(student.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: primaryColor));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Section
              _buildHeader(theme, student, controller, primaryColor),
              const SizedBox(height: 24),
              _buildActionButtons(student, controller, primaryColor),
              const Divider(height: 48),

              // 2. Applications History Section
              _buildSectionTitle(theme, 'applications_history'.tr),
              const SizedBox(height: 16),
              _buildApplicationsHistorySection(theme, controller),
              const SizedBox(height: 24),

              // 3. Evaluation Section
              if (controller.application.value != null &&
                  (controller.application.value!.status == 'Completed' ||
                   controller.application.value!.status == 'Reviewed')) ...[
                _buildSectionTitle(theme, 'company_evaluation'.tr),
                const SizedBox(height: 16),
                _buildEvaluationSection(theme, controller),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(ThemeData theme, StudentModel student, InstructorStudentDetailsController controller, Color primaryColor) {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Icon(Icons.person_outline, size: 48, color: primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            student.fullName,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${student.major.isNotEmpty ? student.major : 'not_specified'.tr} • GPA: ${student.gpa}',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(StudentModel student, InstructorStudentDetailsController controller, Color primaryColor) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => controller.launchProfileUrl(student.cvUrl, 'CV'),
            icon: const Icon(Icons.description_outlined, size: 20),
            label: Text('cv_link'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => controller.launchProfileUrl(student.linkedInUrl, 'LinkedIn'),
            icon: const Icon(Icons.link, size: 20),
            label: Text('linkedin_profile'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildApplicationsHistorySection(ThemeData theme, InstructorStudentDetailsController controller) {
    if (controller.studentApplications.isEmpty) {
      return _buildInfoContainer(theme, 'no_applications_yet'.tr);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.studentApplications.length,
      itemBuilder: (context, index) {
        final app = controller.studentApplications[index];
        final statusColor = _getStatusColor(app.status);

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
            title: Text(app.opportunityTitle ?? 'Opportunity', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              // ملاحظة: استُخدم companyId كقيمة افتراضية، يمكن تغييره لـ app.companyName إذا تمت إضافته للمودل
              child: Text(app.companyId, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(app.status.tr, style: theme.textTheme.bodySmall?.copyWith(color: statusColor, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEvaluationSection(ThemeData theme, InstructorStudentDetailsController controller) {
    final reviewData = controller.review.value;

    if (reviewData == null) {
      return _buildInfoContainer(theme, 'awaiting_evaluation'.tr);
    }

    final double rating = (reviewData['rating'] as num?)?.toDouble() ?? 0.0;
    final String comment = reviewData['comment'] as String? ?? 'no_comment_provided'.tr;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: theme.dividerColor.withOpacity(0.1))),
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('rating'.tr, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Row(
                  children: List.generate(5, (index) => Icon(index < rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 20)),
                ),
              ],
            ),
            const Divider(height: 24),
            Text('comment'.tr, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(comment, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[700], height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoContainer(ThemeData theme, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.dividerColor.withOpacity(0.1))),
      child: Text(text, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Accepted': case 'مقبول': return Colors.green;
      case 'Rejected': case 'مرفوض': return Colors.red;
      case 'Completed': case 'Reviewed': return const Color(0xFF2196F3);
      default: return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Accepted': case 'مقبول': return Icons.check_circle_outline;
      case 'Rejected': case 'مرفوض': return Icons.cancel_outlined;
      case 'Completed': case 'Reviewed': return Icons.task_alt_outlined;
      default: return Icons.hourglass_top_outlined;
    }
  }
}