import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String studentId;   // من الطالب اللي قيم؟
  final String studentName; // عشان نعرض اسمه جنب التقييم
  final String companyId;   // التقييم رايح لأي شركة؟
  final double rating;      // عدد النجوم (مثلاً 4.5)
  final String comment;     // رأي الطالب المكتوب
  final DateTime createdAt; // متى كتب التقييم؟

  ReviewModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.companyId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  // تحويل من Firestore Map إلى Model
  factory ReviewModel.fromMap(Map<String, dynamic> data, String docId) {
    return ReviewModel(
      id: docId,
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? 'طالب مجهول',
      companyId: data['companyId'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      comment: data['comment'] ?? '',
      createdAt: ((data['createdAt'] ?? data['timestamp']) as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // تحويل من Model إلى Map للحفظ
  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'companyId': companyId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }
}