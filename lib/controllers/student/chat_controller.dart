import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/instructor_model.dart';
import '../../models/message_model.dart';

// =============================================================================
// GetX Controller for Student Chat Screen
// =============================================================================
class ChatController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final companyChats = <Map<String, dynamic>>[].obs;
  final assignedInstructor = Rx<InstructorModel?>(null);
  final isLoading = true.obs;
  final selectedTab = 0.obs;

  String? _currentInstructorId;
  final Map<String, String> _partnerNamesCache = {};

  @override
  void onInit() {
    super.onInit();
    _initializeAndListen();
  }

  Future<void> _initializeAndListen() async {
    isLoading.value = true;
    final user = _auth.currentUser;
    if (user == null) {
      isLoading.value = false;
      return;
    }
    await _fetchStudentData(user.uid);
    _listenToChats(user.uid);
  }

  Future<void> _fetchStudentData(String uid) async {
    try {
      // Robustly check all possible student collections
      var studentDoc = await _firestore.collection('Students').doc(uid).get();
      if (!studentDoc.exists) {
        studentDoc = await _firestore.collection('StudentModel').doc(uid).get();
      }
      if (!studentDoc.exists) {
        studentDoc = await _firestore.collection('students').doc(uid).get();
      }
      if (studentDoc.exists) {
        _currentInstructorId = studentDoc.data()?['instructorId'];
        if (_currentInstructorId != null && _currentInstructorId!.isNotEmpty) {
          await _fetchInstructorData(_currentInstructorId!);
        }
      }
    } catch (e) {
      debugPrint("Error fetching student's instructorId: $e");
    }
  }

  Future<void> _fetchInstructorData(String instructorId) async {
    try {
      var doc = await _firestore.collection('Instructors').doc(instructorId).get();
      if (!doc.exists) doc = await _firestore.collection('InstructorModel').doc(instructorId).get();
      if (doc.exists) {
        assignedInstructor.value = InstructorModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      debugPrint("Error fetching instructor data: $e");
    }
  }

  void _listenToChats(String currentUserId) {
    final Map<String, MessageModel> latestMessages = {};

    void processSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) async {
      for (var doc in snapshot.docs) {
        final data = doc.data();
        if (data['timestamp'] == null) data['timestamp'] = Timestamp.now();
        final message = MessageModel.fromMap(data, doc.id);
        final partnerId = message.senderId == currentUserId ? message.receiverId : message.senderId;
        
        if (partnerId != _currentInstructorId) {
          if (!latestMessages.containsKey(partnerId)) {
            latestMessages[partnerId] = message;
          } else if (message.timestamp.isAfter(latestMessages[partnerId]!.timestamp)) {
            latestMessages[partnerId] = message;
          }
        }
      }

      await _categorizeAndEnrichChats(latestMessages);
      isLoading.value = false;
    }

    // فصل الاستعلامات لتجاوز مشاكل الفهارس المركبة (Composite Indexes)
    _firestore.collection('Messages').where('senderId', isEqualTo: currentUserId).snapshots().listen(processSnapshot);
    _firestore.collection('Messages').where('receiverId', isEqualTo: currentUserId).snapshots().listen(processSnapshot);
  }

  Future<void> _categorizeAndEnrichChats(Map<String, MessageModel> latestMessages) async {
    final List<Map<String, dynamic>> newCompanyChats = [];

    for (var entry in latestMessages.entries) {
      final partnerId = entry.key;
      final message = entry.value;

      final partnerName = await _getPartnerName(partnerId);

      final chatData = {
        'partnerId': partnerId,
        'partnerName': partnerName,
        'lastMessage': message,
      };

      newCompanyChats.add(chatData);
    }

    newCompanyChats.sort((a, b) => (b['lastMessage'] as MessageModel).timestamp.compareTo((a['lastMessage'] as MessageModel).timestamp));

    companyChats.value = newCompanyChats;
  }

  Future<String> _getPartnerName(String partnerId) async {
    if (_partnerNamesCache.containsKey(partnerId)) {
      return _partnerNamesCache[partnerId]!;
    }

    String name = 'Unknown User';
    try {
      DocumentSnapshot doc = await _firestore.collection('Companies').doc(partnerId).get();
      if (!doc.exists) {
        doc = await _firestore.collection('CompanyModel').doc(partnerId).get();
      }
      if (!doc.exists) {
        doc = await _firestore.collection('companies').doc(partnerId).get();
      }
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        name = data['name'] ?? data['companyName'] ?? 'Unknown Company';
      }
    } catch (e) {
      debugPrint("Error fetching partner name for $partnerId: $e");
    }
    
    final finalName = name.trim().isEmpty ? 'Company' : name.trim();
    _partnerNamesCache[partnerId] = finalName;
    return finalName;
  }
}