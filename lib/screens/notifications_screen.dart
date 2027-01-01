import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// =============================================================================
// 1. Notification Model
// =============================================================================
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  NotificationModel({required this.id, required this.title, required this.body, required this.createdAt, required this.isRead});

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      id: id,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] ?? false,
    );
  }
}

// =============================================================================
// 2. Notifications Controller (GetX)
// =============================================================================
class NotificationsController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  final notifications = <NotificationModel>[].obs;
  final unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToNotifications();
  }

  void _listenToNotifications() {
    final user = _auth.currentUser;
    if (user == null) return;

    _firestore
        .collection('Notifications')
        .where(Filter.or(Filter('userId', isEqualTo: user.uid), Filter('studentId', isEqualTo: user.uid)))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      final notifs = snapshot.docs.map((doc) => NotificationModel.fromMap(doc.data(), doc.id)).toList();
      notifications.assignAll(notifs);
      unreadCount.value = notifs.where((n) => !n.isRead).length;
    });
  }

  Future<void> markAsRead(String id) async {
    await _firestore.collection('Notifications').doc(id).update({'isRead': true});
  }

  Future<void> markAllAsRead() async {
    final unreadDocs = notifications.where((n) => !n.isRead);
    if (unreadDocs.isEmpty) return;

    final batch = _firestore.batch();
    for (var n in unreadDocs) {
      batch.update(_firestore.collection('Notifications').doc(n.id), {'isRead': true});
    }
    await batch.commit();
  }
}

// =============================================================================
// 3. Notification Bell Widget (أيقونة الجرس لإضافتها في أي مكان)
// =============================================================================
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationsController());
    return IconButton(
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none_outlined),
          Obx(() {
            if (controller.unreadCount.value > 0) {
              return Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                  child: Text(
                    controller.unreadCount.value.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      onPressed: () => Get.to(() => const NotificationsScreen()),
    );
  }
}

// =============================================================================
// 4. Notification Center Screen
// =============================================================================
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationsController>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.done_all), tooltip: 'Mark all as read', onPressed: controller.markAllAsRead)
        ],
      ),
      body: Obx(() {
        if (controller.notifications.isEmpty) {
          return Center(child: Text('No notifications yet', style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)));
        }
        return ListView.separated(
          itemCount: controller.notifications.length,
          separatorBuilder: (context, index) => Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
          itemBuilder: (context, index) {
            final notif = controller.notifications[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              tileColor: notif.isRead ? Colors.transparent : const Color(0xFF6D28D9).withOpacity(0.05),
              leading: CircleAvatar(
                backgroundColor: notif.isRead ? theme.dividerColor.withOpacity(0.1) : const Color(0xFF6D28D9).withOpacity(0.2),
                child: Icon(Icons.notifications_active_outlined, color: notif.isRead ? Colors.grey : const Color(0xFF6D28D9)),
              ),
              title: Text(notif.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold)),
              subtitle: Padding(padding: const EdgeInsets.only(top: 4.0), child: Text(notif.body, style: theme.textTheme.bodyMedium)),
              trailing: Text(DateFormat('hh:mm a').format(notif.createdAt), style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
              onTap: () {
                if (!notif.isRead) controller.markAsRead(notif.id);
              },
            );
          },
        );
      }),
    );
  }
}