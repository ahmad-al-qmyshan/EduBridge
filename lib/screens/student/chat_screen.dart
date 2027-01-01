import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/student/chat_controller.dart';
import '../../models/message_model.dart';
import 'package:edubridge/screens/company/direct_chat_screen.dart';
import '../../controllers/connection_requests_section.dart';
import '../../controllers/communication_requests_controller.dart';

// =============================================================================
// Chat Screen View
// =============================================================================
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Injecting the ChatController
    final controller = Get.put(ChatController());
    final commController = Get.put(CommunicationRequestsController());
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text('communication'.tr),
          centerTitle: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          bottom: TabBar(
            onTap: (index) => controller.selectedTab.value = index,
            indicatorColor: const Color(0xFF6D28D9), // EduBridge Purple
            labelColor: const Color(0xFF6D28D9),
            unselectedLabelColor: Colors.grey,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'companies'.tr),
              Tab(text: 'instructors'.tr),
            ],
          ),
        ),
        body: Column(
          children: [
            const ConnectionRequestsSection(),
            Expanded(
              child: Obx(() {
                if (controller.selectedTab.value == 0) {
                  return _buildChatList(
                    chats: controller.companyChats,
                    theme: theme,
                    isCompany: true,
                  );
                } else {
                  return _buildInstructorsTab(theme, controller, commController);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructorsTab(ThemeData theme, ChatController chatController, CommunicationRequestsController commController) {
    return Obx(() {
      final instructor = chatController.assignedInstructor.value;
      final hasPending = commController.hasSentPendingRequest.value;

      if (instructor != null) {
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: theme.dividerColor.withOpacity(0.1),
                child: Icon(
                  Icons.school_outlined,
                  color: Colors.grey[600],
                  size: 28,
                ),
              ),
              title: Text(
                instructor.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'academic_supervisor'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
              trailing: const Icon(Icons.chat_bubble_outline, color: Color(0xFF6D28D9)),
              onTap: () {
                Get.to(() => const DirectChatScreen(), arguments: {
                  'receiverId': instructor.id,
                  'partnerName': instructor.name,
                });
              },
            ),
          ],
        );
      } else {
        if (hasPending) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.hourglass_top_outlined, size: 80, color: theme.dividerColor),
                const SizedBox(height: 16),
                Text('request_pending_approval'.tr, style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)),
              ],
            ),
          );
        } else {
          return _buildInstructorSelection(theme, commController);
        }
      }
    });
  }

  Widget _buildInstructorSelection(ThemeData theme, CommunicationRequestsController commController) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 40),
          Icon(Icons.person_search_outlined, size: 80, color: const Color(0xFF6D28D9).withOpacity(0.5)),
          const SizedBox(height: 20),
          Text(
            'academic_supervisor'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'no_supervisor_yet'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey, height: 1.5),
          ),
          const SizedBox(height: 40),
          
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: commController.searchInstructorController,
                  decoration: InputDecoration(
                    hintText: 'enter_academic_id'.tr,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.2))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6D28D9))),
                    filled: true,
                    fillColor: theme.cardColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: commController.searchInstructor,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6D28D9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Icon(Icons.search),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Obx(() {
            if (commController.searchError.value.isNotEmpty) {
              return Text(commController.searchError.value, style: const TextStyle(color: Colors.redAccent, fontSize: 13));
            }
            return const SizedBox.shrink();
          }),
          
          const SizedBox(height: 20),
          Obx(() {
            final instructor = commController.searchedInstructor.value;
            if (instructor == null) return const SizedBox.shrink();
            return Card(
              color: theme.cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: const Color(0xFF6D28D9).withOpacity(0.5))),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(backgroundColor: const Color(0xFF6D28D9).withOpacity(0.1), child: const Icon(Icons.person, color: Color(0xFF6D28D9))),
                title: Text(instructor.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(instructor.major),
                trailing: const Icon(Icons.check_circle, color: Colors.green),
              ),
            );
          }),
          const SizedBox(height: 20),
          Obx(() => ElevatedButton(
            onPressed: (commController.searchedInstructor.value == null || commController.isSendingInstructorRequest.value) ? null : commController.sendRequestToInstructor,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6D28D9), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), padding: const EdgeInsets.symmetric(vertical: 16), elevation: 0),
            child: commController.isSendingInstructorRequest.value
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('send_request'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          )),
        ],
      ),
    );
  }

  Widget _buildChatList({
    required RxList<Map<String, dynamic>> chats,
    required ThemeData theme,
    required bool isCompany,
  }) {
    return Obx(() {
      if (chats.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: 80,
                color: theme.dividerColor,
              ),
              const SizedBox(height: 16),
              Text(
                'no_messages_yet'.tr,
                style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: chats.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: theme.dividerColor.withOpacity(0.1),
          indent: 80, // Aligns divider with text, skipping the avatar
        ),
        itemBuilder: (context, index) {
          final chat = chats[index];
          final MessageModel lastMessage = chat['lastMessage'];
          final isRead = lastMessage.isRead;
          final timestamp = lastMessage.timestamp;
          final String partnerId = chat['partnerId'] ?? '';
          String partnerName = chat['partnerName'] ?? 'Unknown';

          // Format time to HH:MM format
          final timeString = "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}";

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: theme.dividerColor.withOpacity(0.1),
              child: Icon(
                isCompany ? Icons.business_outlined : Icons.person_outline,
                color: Colors.grey[600],
                size: 28,
              ),
            ),
            title: Text(
              partnerName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: isRead ? FontWeight.w600 : FontWeight.bold,
              ),
            ),
            subtitle: Text(
              lastMessage.content,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isRead ? Colors.grey : theme.colorScheme.onSurface,
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(timeString, style: theme.textTheme.bodySmall?.copyWith(color: isRead ? Colors.grey : const Color(0xFF6D28D9))),
                const SizedBox(height: 6),
                if (!isRead) Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFF6D28D9), shape: BoxShape.circle)),
              ],
            ),
            onTap: () {
              Get.to(() => const DirectChatScreen(), arguments: {
                'receiverId': partnerId,
                'partnerName': partnerName,
              });
            },
          );
        },
      );
    });
  }
}