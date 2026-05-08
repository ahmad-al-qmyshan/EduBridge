import 'package:edubridge/screens/company/direct_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/application_model.dart';
import 'package:edubridge/company_applications_controller.dart';

class ApplicantCard extends StatelessWidget {
  final ApplicationModel application;
  final CompanyApplicationsController controller;
  final String? major;
  final double? gpa;
  final bool isPendingTab;
  final bool isAcceptedTab;

  const ApplicantCard({
    super.key,
    required this.application,
    required this.controller,
    this.major,
    this.gpa,
    this.isPendingTab = false,
    this.isAcceptedTab = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF2196F3);

    // استخراج بيانات الطالب من الخريطة المجلوبة مسبقاً في المتحكم
    final studentData = controller.studentDetails[application.studentId];
    final String? cvUrl = studentData?['cvUrl']?.toString();
    final String? linkedInUrl = studentData?['linkedInUrl']?.toString();

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
      ),
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: primaryColor.withOpacity(0.1),
                  foregroundColor: primaryColor,
                  child: const Icon(Icons.person_outline),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.studentName ?? 'unknown_student'.tr,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${'applied_for'.tr}: ${application.opportunityTitle ?? 'not_specified'.tr}',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                // زر الدردشة مع الطالب
                IconButton(
                  onPressed: () {
                    Get.to(() => const DirectChatScreen(), arguments: {
                      'companyId': application.companyId,
                      'studentId': application.studentId,
                      'partnerName': application.studentName ?? 'unknown_student'.tr,
                    });
                  },
                  icon: const Icon(Icons.chat_bubble_outline),
                  color: primaryColor,
                  tooltip: 'Chat with Student',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: theme.dividerColor.withOpacity(0.1), height: 1),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildDetailItem(
                    theme,
                    Icons.school_outlined,
                    'major'.tr,
                    major ?? 'not_specified'.tr,
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    theme,
                    Icons.score_outlined,
                    'gpa'.tr,
                    gpa != null ? gpa.toString() : 'not_specified'.tr,
                  ),
                ),
              ],
            ),

            // قسم روابط الطالب الديناميكية (لينكد إن والسيرة الذاتية)
            if ((cvUrl ?? '').isNotEmpty || (linkedInUrl ?? '').isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  if ((cvUrl ?? '').isNotEmpty)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => controller.launchProfileUrl(cvUrl),
                        icon: const Icon(Icons.description_outlined, size: 18),
                        label: Text('cv_link'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          elevation: 0,
                        ),
                      ),
                    ),
                  if ((cvUrl ?? '').isNotEmpty && (linkedInUrl ?? '').isNotEmpty)
                    const SizedBox(width: 12),
                  if ((linkedInUrl ?? '').isNotEmpty)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => controller.launchProfileUrl(linkedInUrl),
                        icon: const Icon(Icons.link, size: 18),
                        label: Text('linkedin_profile'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryColor,
                          side: const BorderSide(color: primaryColor),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            // الأزرار تظهر بشكل إجباري إذا كانت البطاقة معروضة في قائمة "قيد الانتظار"
            if (isPendingTab) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => controller.rejectApplication(application),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text('reject'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => controller.acceptApplication(application),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text('accept'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
            
            // Complete Internship Button (For Accepted Tab)
            if (isAcceptedTab && (application.status == 'Accepted' || application.status == 'مقبول')) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => controller.completeInternship(application),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, // Success Green
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text('complete_internship'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(ThemeData theme, IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}