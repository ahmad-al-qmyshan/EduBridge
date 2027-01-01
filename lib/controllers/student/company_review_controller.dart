import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Strict Data Model for Company Reviews
class ReviewModel {
  final String id;
  final String companyId;
  final String studentId;
  final String studentName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.companyId,
    required this.studentId,
    required this.studentName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyId': companyId,
      'studentId': studentId,
      'studentName': studentName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }
}

/// GetX Controller for Handling Review Submissions
class CompanyReviewController extends GetxController {
  // --- Observable State ---
  final rating = 5.0.obs;
  final comment = ''.obs;
  final isSubmitting = false.obs;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Business Logic ---
  Future<void> submitReview(String companyId) async {
    try {
      isSubmitting.value = true;

      // 1. Fetch current logged-in student's ID
      final User? user = _auth.currentUser;
      if (user == null) throw Exception("User is not logged in.");
      
      final String studentId = user.uid;

      // 2. Fetch the Student Name from Firestore
      String studentName = "Unknown Student";
      var studentDoc = await _firestore.collection('Students').doc(studentId).get();
      if (!studentDoc.exists) studentDoc = await _firestore.collection('StudentModel').doc(studentId).get();
      if (!studentDoc.exists) studentDoc = await _firestore.collection('students').doc(studentId).get();
      
      if (studentDoc.exists && studentDoc.data() != null) {
        final data = studentDoc.data()!;
        studentName = "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}".trim();
      }

      // 3. Construct ReviewModel
      final docRef = _firestore.collection('Reviews').doc();
      
      final review = ReviewModel(
        id: docRef.id,
        companyId: companyId,
        studentId: studentId,
        studentName: studentName.isNotEmpty ? studentName : "Student",
        rating: rating.value,
        comment: comment.value.trim(),
        createdAt: DateTime.now(),
      );

      // 4. Push to Firestore
      await docRef.set(review.toMap());

      // 5. Success Feedback
      Get.snackbar('Success', 'Thank you! Your review has been submitted.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF6D28D9),
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to submit review: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white);
    } finally {
      isSubmitting.value = false;
    }
  }
}