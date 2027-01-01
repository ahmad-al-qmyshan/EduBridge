import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String receiverId; // الشخص اللي بيوصله التنبيه (طالب أو شركة)
  final String title;      // عنوان التنبيه (مثلاً: تحديث حالة الطلب)
  final String body;       // نص التنبيه التفصيلي
  final DateTime timestamp; // وقت وصول التنبيه
  final bool isRead;       // هل فتحه المستخدم أو لا؟ (عشان النقطة الحمراء)

  NotificationModel({
    required this.id,
    required this.receiverId,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> data, String docId) {
    return NotificationModel(
      id: docId,
      receiverId: data['receiverId'] ?? data['userId'] ?? data['studentId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      timestamp: ((data['timestamp'] ?? data['createdAt']) as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'receiverId': receiverId,
      'title': title,
      'body': body,
      'timestamp': timestamp,
      'isRead': isRead,
    };
  }
}