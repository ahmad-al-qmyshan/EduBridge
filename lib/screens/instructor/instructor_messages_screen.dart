import 'package:edubridge/instructor_messages_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../chat_screen.dart'; // 1-on-1 Direct Chat Screen
import '../../controllers/connection_requests_section.dart';

class InstructorMessagesScreen extends StatelessWidget {
  const InstructorMessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorMessagesController());
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF2196F3);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('communication'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          const ConnectionRequestsSection(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator(color: primaryColor));
              }

              if (controller.assignedStudents.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 80, color: theme.dividerColor),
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
                padding: const EdgeInsets.all(20),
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
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: primaryColor.withOpacity(0.1),
                        child: const Icon(Icons.person_outline, color: primaryColor),
                      ),
                      title: Text(student.fullName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Text(student.major.isNotEmpty ? student.major : 'not_specified'.tr, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
                      ),
                      trailing: const Icon(Icons.chat_bubble_outline, size: 20, color: primaryColor),
                      onTap: () {
                        // Passing the current instructor as 'companyId' securely feeds the DirectChatController logic
                        Get.to(() => const ChatScreen(), arguments: {
                          'companyId': controller.currentUserId,
                          'studentId': student.id,
                          'receiverName': student.fullName,
                        });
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
}