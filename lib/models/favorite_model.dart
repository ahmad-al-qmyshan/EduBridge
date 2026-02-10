import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteModel {
  final String id;
  final String studentId;   // معرف الطالب
  final String companyId;   // معرف الشركة المفضلة
  final String companyName; // لسرعة العرض
  final String companyLogo; // لعرض الشعار في قائمة المفضلات
  final DateTime createdAt;

  FavoriteModel({
    required this.id,
    required this.studentId,
    required this.companyId,
    required this.companyName,
    required this.companyLogo,
    required this.createdAt,
  });

  factory FavoriteModel.fromMap(Map<String, dynamic> data, String docId) {
    return FavoriteModel(
      id: docId,
      studentId: data['studentId'] ?? '',
      companyId: data['companyId'] ?? '',
      companyName: data['companyName'] ?? '',
      companyLogo: data['companyLogo'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'companyId': companyId,
      'companyName': companyName,
      'companyLogo': companyLogo,
      'createdAt': createdAt,
    };
  }
}