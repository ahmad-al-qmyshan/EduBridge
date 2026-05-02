import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../models/message_model.dart';

// =============================================================================
// GetX Controller for Student Chat Screen
// =============================================================================
class ChatController extends GetxController with GetSingleTickerProviderStateMixin {
  late TabController tabController;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Observable lists to hold grouped chat threads
  // Maps contain 'partnerId', 'partnerName', and 'lastMessage' (MessageModel)
  final companyChats = <Map<String, dynamic>>[].obs;
  final instructorChats = <Map<String, dynamic>>[].obs;

  // Local cache to avoid repeated Firestore reads for user names
  final Map<String, String> _partnerNames = {};
  final Map<String, String> _partnerRoles = {};

  @override
  void onInit() {
    super.onInit();
    // Initialize TabController for 2 tabs: Companies & Instructors
    tabController = TabController(length: 2, vsync: this);
    
    // Listen to real-time Firestore messages
    _listenToRealMessages();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  void _listenToRealMessages() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Create a real-time stream for Messages collection where current user is involved
    _firestore
        .collection('Messages')
        .where(Filter.or(
          Filter('senderId', isEqualTo: uid),
          Filter('receiverId', isEqualTo: uid),
        ))
        .snapshots()
        .map((snapshot) {
          // Convert raw doc.data() map into actual MessageModel objects 
          return snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
              .toList();
        })
        .listen((List<MessageModel> messages) async {
      
      Map<String, MessageModel> latestMessages = {};

      for (MessageModel message in messages) {
        // Determine who the partner is in this conversation
        String partnerId = message.senderId == uid ? message.receiverId : message.senderId;

        // Group by partnerId and keep only the latest message
        if (!latestMessages.containsKey(partnerId)) {
          latestMessages[partnerId] = message;
        } else {
          if (message.timestamp.isAfter(latestMessages[partnerId]!.timestamp)) {
            latestMessages[partnerId] = message;
          }
        }
      }

      List<Map<String, dynamic>> tempCompanyChats = [];
      List<Map<String, dynamic>> tempInstructorChats = [];

      for (var entry in latestMessages.entries) {
        String partnerId = entry.key;
        MessageModel lastMsg = entry.value;

        // Fetch partner details if not already in local cache
        if (!_partnerNames.containsKey(partnerId)) {
          var companyDoc = await _firestore.collection('CompanyModel').doc(partnerId).get();
          if (companyDoc.exists && companyDoc.data() != null) {
            _partnerNames[partnerId] = companyDoc.data()!['name'] ?? 'Company';
            _partnerRoles[partnerId] = 'company';
          } else {
            var instructorDoc = await _firestore.collection('InstructorModel').doc(partnerId).get();
            if (instructorDoc.exists && instructorDoc.data() != null) {
              final data = instructorDoc.data()!;
              final name = "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}".trim();
              _partnerNames[partnerId] = name.isNotEmpty ? name : 'Instructor';
              _partnerRoles[partnerId] = 'instructor';
            } else {
              _partnerNames[partnerId] = 'Unknown User';
              _partnerRoles[partnerId] = 'company'; // Default fallback
            }
          }
        }

        // Distribute into respective tab lists
        if (_partnerRoles[partnerId] == 'instructor') {
          tempInstructorChats.add({
            'partnerId': partnerId,
            'partnerName': _partnerNames[partnerId],
            'lastMessage': lastMsg,
          });
        } else {
          tempCompanyChats.add({
            'partnerId': partnerId,
            'partnerName': _partnerNames[partnerId],
            'lastMessage': lastMsg,
          });
        }
      }

      // Sort threads showing the most recent messages first
      tempCompanyChats.sort((a, b) => (b['lastMessage'] as MessageModel).timestamp.compareTo((a['lastMessage'] as MessageModel).timestamp));
      tempInstructorChats.sort((a, b) => (b['lastMessage'] as MessageModel).timestamp.compareTo((a['lastMessage'] as MessageModel).timestamp));

      // Update the observable reactive lists
      companyChats.assignAll(tempCompanyChats);
      instructorChats.assignAll(tempInstructorChats);
    }, onError: (error) {
      debugPrint("Error listening to messages stream: $error");
    });
  }
}