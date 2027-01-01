import 'package:edubridge/controllers/chat_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/message_model.dart';

/// COMPLETE, 100% STATIC AND REACTIVE CHAT SCREEN
/// Eradicated AnimationController, SingleTickerProviderStateMixin, and LateInitializationError.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DirectChatController());
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final args = Get.arguments as Map<String, dynamic>?;
    // Default fallback if receiverName isn't explicitly passed, though passing it is recommended.
    final receiverName = args?['receiverName'] ?? 'Chat';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(receiverName, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        shadowColor: theme.dividerColor.withOpacity(0.1),
        iconTheme: theme.iconTheme,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: theme.dividerColor.withOpacity(0.1), height: 1.0),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF6D28D9)));
                }
  
                if (controller.messages.isEmpty) {
                  return Center(
                    child: Text(
                      'no_messages_yet'.tr,
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                  );
                }
  
                // Plain, highly stable ListView.builder with ZERO animations
                return ListView.builder(
                  reverse: true, 
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    final message = controller.messages[index];
                    final isMe = message.senderId == controller.currentUserId;
                    return _buildChatBubble(message, isMe, theme, isDark);
                  },
                );
              }),
            ),
            _buildMessageInput(controller, theme, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBubble(MessageModel message, bool isMe, ThemeData theme, bool isDark) {
    const primaryPurple = Color(0xFF6D28D9);
    final receiverColor = isDark ? Colors.grey[800]! : Colors.grey[200]!;
    final textColor = isMe ? Colors.white : (isDark ? Colors.white : Colors.black87);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12.0),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(
          color: isMe ? primaryPurple : receiverColor,
          // Fully rounded bubble, flattening the corner pointing to the speaker 
          borderRadius: BorderRadius.circular(12).copyWith(
            bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(12),
            bottomLeft: !isMe ? const Radius.circular(0) : const Radius.circular(12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(color: textColor, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              DateFormat('hh:mm a').format(message.timestamp),
              style: TextStyle(
                color: isMe ? Colors.white70 : Colors.grey[500],
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput(DirectChatController controller, ThemeData theme, bool isDark) {
    const primaryPurple = Color(0xFF6D28D9);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: isDark ? Colors.grey[900] : Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => controller.sendMessage(),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: primaryPurple,
            radius: 24,
            child: IconButton(
              icon: const Icon(Icons.send_outlined, color: Colors.white, size: 20),
              onPressed: controller.sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}