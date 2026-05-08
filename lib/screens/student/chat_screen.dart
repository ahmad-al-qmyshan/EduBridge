import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/student/chat_controller.dart';
import '../../models/message_model.dart';
import 'package:edubridge/screens/company/direct_chat_screen.dart';

// =============================================================================
// Chat Screen View
// =============================================================================
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Injecting the ChatController
    final controller = Get.put(ChatController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Messages'),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        bottom: TabBar(
          controller: controller.tabController,
          indicatorColor: const Color(0xFF2196F3), // Vibrant Blue
          labelColor: const Color(0xFF2196F3),
          unselectedLabelColor: Colors.grey,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Companies'),
            Tab(text: 'Instructors'),
          ],
        ),
      ),
      body: TabBarView(
        controller: controller.tabController,
        children: [
          // Tab 1: Companies Chat List
          _buildChatList(
            chats: controller.companyChats,
            theme: theme,
            isCompany: true,
          ),
          // Tab 2: Instructors Chat List
          _buildChatList(
            chats: controller.instructorChats,
            theme: theme,
            isCompany: false,
          ),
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
                'No messages yet. Start a conversation!',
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

          return FutureBuilder<DocumentSnapshot>(
            // نجلب اسم الشركة بشكل دائم لضمان ظهوره بشكل صحيح وتحديثه لحظياً
            future: partnerId.isNotEmpty
                ? FirebaseFirestore.instance.collection(isCompany ? 'Companies' : 'Instructors').doc(partnerId).get()
                : null,
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>?;
                partnerName = data?['companyName'] ?? data?['name'] ?? data?['fullName'] ?? data?['firstName'] ?? partnerName;
              }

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
                    color: isRead ? Colors.grey : theme.colorScheme.onBackground,
                  ),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(timeString, style: theme.textTheme.bodySmall?.copyWith(color: isRead ? Colors.grey : const Color(0xFF2196F3))),
                    const SizedBox(height: 6),
                    if (!isRead) Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFF2196F3), shape: BoxShape.circle)),
                  ],
                ),
                onTap: () {
                  final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
                  Get.to(() => const DirectChatScreen(), arguments: {
                    'companyId': partnerId,
                    'studentId': currentUserId,
                    'partnerName': partnerName,
                  });
                },
              );
            }
          );
        },
      );
    });
  }
}