import 'package:edubridge/screens/company/company_students_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/application_model.dart';
import '../../models/student_model.dart';

class CompanyStudentsScreen extends StatelessWidget {
  const CompanyStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CompanyStudentsController());
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);
          
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: AppBar(
              title: Text('student_management'.tr),
              centerTitle: true,
              backgroundColor: theme.scaffoldBackgroundColor,
              elevation: 0,
              bottom: TabBar(
                indicatorColor: const Color(0xFF2196F3),
                labelColor: const Color(0xFF2196F3),
                unselectedLabelColor: Colors.grey,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: 'current_students'.tr),
                  Tab(text: 'applicants'.tr),
                ],
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () => _showBroadcastBottomSheet(context, controller, theme, tabController),
                    icon: const Icon(Icons.campaign_outlined),
                    label: Text(
                      'broadcast_message'.tr,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2196F3),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
                    }
                    return TabBarView(
                      children: [
                        _buildStudentsList(controller.currentStudents, controller, theme),
                        _buildStudentsList(controller.newApplicants, controller, theme),
                      ],
                    );
                  }),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildStudentsList(List<ApplicationModel> list, CompanyStudentsController controller, ThemeData theme) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.group_off_outlined, size: 64, color: theme.dividerColor),
            const SizedBox(height: 16),
            Text(
              'no_students_found'.tr,
              style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final app = list[index];
        final StudentModel? student = controller.studentDetails[app.studentId];
        
        final String name = student?.fullName.trim().isNotEmpty == true ? student!.fullName : (app.studentName ?? 'unknown_student'.tr);
        final String major = student?.major.isNotEmpty == true ? student!.major : 'major_not_provided'.tr;
        final String gpa = student != null ? student.gpa.toStringAsFixed(2) : 'n_a'.tr;

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
          ),
          color: theme.cardColor,
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF2196F3).withOpacity(0.1),
              child: const Icon(Icons.person_outline, color: Color(0xFF2196F3)),
            ),
            title: Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Text('$major • ${'gpa'.tr}: $gpa', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
            childrenPadding: const EdgeInsets.all(16),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Divider(),
              Text('${'opportunity'.tr}: ${app.opportunityTitle ?? 'n_a'.tr}', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text('${'applied_on'.tr}: ${app.appliedDate.toLocal().toString().split(' ')[0]}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.chat_bubble_outline, color: Color(0xFF2196F3)),
                  tooltip: 'chat_with_student'.tr,
                  onPressed: () {
                    // Future Navigation logic: Get.to(() => ChatScreen(partnerId: app.studentId));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBroadcastBottomSheet(BuildContext context, CompanyStudentsController controller, ThemeData theme, TabController tabController) {
    final TextEditingController messageController = TextEditingController();
    
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          top: 24, left: 24, right: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'broadcast_message'.tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'broadcast_desc'.tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: messageController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'type_message_here'.tr,
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.1))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2196F3))),
                ),
              ),
              const SizedBox(height: 24),
              Obx(() => ElevatedButton(
                onPressed: controller.isSending.value ? null : () {
                  final targetList = tabController.index == 0 ? controller.currentStudents : controller.newApplicants;
                  if (targetList.isEmpty) {
                    Get.snackbar('Warning', 'No students in the selected tab to send a message to.', backgroundColor: Colors.orangeAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
                    return;
                  }
                  controller.sendBroadcastMessage(targetList, messageController.text);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: controller.isSending.value 
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('send_message'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              )),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}