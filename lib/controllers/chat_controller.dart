import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/message_model.dart';

class DirectChatController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final messages = <MessageModel>[].obs;
  final messageController = TextEditingController();
  final isLoading = true.obs;

  late String currentUserId;
  late String receiverId;

  @override
  void onInit() {
    super.onInit();
    
    final args = Get.arguments as Map<String, dynamic>?;
    currentUserId = _auth.currentUser?.uid ?? '';

    // New generic way to get receiverId, which is preferred
    receiverId = args?['receiverId'] ?? '';

    // Fallback for old argument style for backward compatibility
    if (receiverId.isEmpty) {
      final companyOrInstructorId = args?['companyId'] ?? '';
      final studentId = args?['studentId'] ?? '';
      // Determine the receiver based on who is currently logged in.
      receiverId = (currentUserId == studentId) ? companyOrInstructorId : studentId;
    }
    
    if (currentUserId.isNotEmpty && receiverId.isNotEmpty) {
      listenToMessages();
    } else {
      isLoading.value = false;
      Get.snackbar('Error', 'Invalid chat parameters provided.');
    }
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }

  /// 100% Symmetric Chat Room ID Generator
  String getChatRoomId(String id1, String id2) {
    if (id1.compareTo(id2) > 0) {
      return '${id1}_$id2';
    } else {
      return '${id2}_$id1';
    }
  }

  /// Creates a real-time listener for messages exclusively between these two participants.
  void listenToMessages() {
    final Map<String, MessageModel> localMessagesMap = {};
    
    void processSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
      for (var doc in snapshot.docs) {
        try {
          final data = doc.data();
          if (data['timestamp'] == null) {
            data['timestamp'] = Timestamp.now(); 
          }
          localMessagesMap[doc.id] = MessageModel.fromMap(data, doc.id);
        } catch (e) {
          debugPrint("Error parsing message: $e");
        }
      }
      
      final loadedMessages = localMessagesMap.values.toList();
      loadedMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      messages.value = loadedMessages;
      isLoading.value = false;
    }

    // الاستماع الموحد للرسائل باستخدام المعرف المتماثل
    final String roomId = getChatRoomId(currentUserId, receiverId);
    _firestore.collection('Messages')
      .where('chatRoomId', isEqualTo: roomId)
      .snapshots().listen(processSnapshot, onError: (e) => print("Sync Error: $e"));
  }

  Future<void> sendMessage() async {
    final content = messageController.text.trim();
    if (content.isEmpty) return;

    messageController.clear();

    try {
      final docRef = _firestore.collection('Messages').doc();
      final newMessage = MessageModel(
        id: docRef.id,
        senderId: currentUserId,
        receiverId: receiverId,
        content: content,
        timestamp: DateTime.now(), // Ignored by Firestore, overwritten by serverTimestamp in toMap
        isRead: false,
      );

      // التحديث المباشر للواجهة (Optimistic Update) لتظهر الرسالة صاروخياً
      messages.insert(0, newMessage);

      // إضافة المعرف المتماثل (chatRoomId) للمستند
      final Map<String, dynamic> messageData = newMessage.toMap();
      messageData['chatRoomId'] = getChatRoomId(currentUserId, receiverId);

      await docRef.set(messageData);
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white);
    }
  }
}