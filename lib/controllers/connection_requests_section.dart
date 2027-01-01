import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/communication_requests_controller.dart';

class ConnectionRequestsSection extends StatelessWidget {
  const ConnectionRequestsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CommunicationRequestsController());
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.pendingRequests.isEmpty) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0, bottom: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'connection_requests'.tr,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.pendingRequests.length,
              itemBuilder: (context, index) {
                final req = controller.pendingRequests[index];
                final isStudent = controller.currentUserRole == 'Student';
                
                final requestId = req['id'];
                final relatedUserId = isStudent ? req['instructorId'] : req['studentId'];
                final relatedUserName = isStudent ? req['instructorName'] : req['studentName'];
                
                final titleText = isStudent 
                    ? '${'instructor_request'.tr} ($relatedUserName)'
                    : '${'student_request'.tr} ($relatedUserName)';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: const Color(0xFF6D28D9).withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: const Color(0xFF6D28D9).withOpacity(0.3)),
                  ),
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_add_alt_1_outlined, color: Color(0xFF6D28D9)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(titleText, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => controller.declineRequest(requestId),
                                style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                                child: Text('decline'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => controller.acceptRequest(requestId, relatedUserId),
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6D28D9), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                                child: Text('accept'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }
}