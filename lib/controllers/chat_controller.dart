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
    
    // Extracting arguments passed when navigating to the ChatScreen
    final args = Get.arguments as Map<String, dynamic>?;
    final companyId = args?['companyId'] ?? '';
    final studentId = args?['studentId'] ?? '';

    currentUserId = _auth.currentUser?.uid ?? '';
    
    // Determine the receiver based on who is currently logged in.
    // If the logged-in user is the student, the receiver is the company (and vice versa).
    receiverId = (currentUserId == studentId) ? companyId : studentId;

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

  /// Creates a real-time listener for messages exclusively between these two participants.
  void listenToMessages() {
    _firestore
        .collection('Messages')
        .where(Filter.or(
          Filter.and(
            Filter('senderId', isEqualTo: currentUserId),
            Filter('receiverId', isEqualTo: receiverId),
          ),
          Filter.and(
            Filter('senderId', isEqualTo: receiverId),
            Filter('receiverId', isEqualTo: currentUserId),
          ),
        ))
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      
      final List<MessageModel> loadedMessages = [];
      for (var doc in snapshot.docs) {
        try {
          final data = doc.data();
          // حل مشكلة (Pending Writes) عندما يكون الوقت فارغاً محلياً قبل اعتماده من السيرفر
          if (data['timestamp'] == null) {
            data['timestamp'] = Timestamp.now(); 
          }
          loadedMessages.add(MessageModel.fromMap(data, doc.id));
        } catch (e) {
          debugPrint("Error parsing message: $e");
        }
      }

      messages.value = loadedMessages;
      isLoading.value = false;
    }, onError: (e) {
      isLoading.value = false;
      print("Real-time Chat Sync Error: $e");
    });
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

      await docRef.set(newMessage.toMap());
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white);
    }
  }
}