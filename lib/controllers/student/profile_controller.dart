import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class StudentModel {
  final String name;
  final String major;
  final String universityId;
  final double gpa;
  final String email;
  final String phone;

  StudentModel({
    required this.name,
    required this.major,
    required this.universityId,
    required this.gpa,
    required this.email,
    required this.phone,
  });

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      // Fallback for names in case older schemas used firstName/lastName
      name: map['name'] ?? "${map['firstName'] ?? ''} ${map['lastName'] ?? ''}".trim(),
      major: map['major'] ?? 'Not Specified',
      universityId: map['universityId'] ?? 'Unknown ID',
      gpa: (map['gpa'] as num?)?.toDouble() ?? 0.0,
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
    );
  }
}

class ProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = true.obs;
  Rx<StudentModel?> student = Rx<StudentModel?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user == null) return;

      var doc = await _firestore.collection('Students').doc(user.uid).get();
      if (!doc.exists) doc = await _firestore.collection('StudentModel').doc(user.uid).get();
      if (!doc.exists) doc = await _firestore.collection('students').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        student.value = StudentModel.fromMap(doc.data()!);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load profile: $e');
    } finally {
      isLoading.value = false;
    }
  }
}