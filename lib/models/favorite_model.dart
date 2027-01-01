import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteModel {
  final String id;
  final String studentId;        // Student ID
  final String companyId;        // Company ID
  final String companyName;      // Company Name
  final String companyLogo;      // Company Logo
  final String opportunityId;    // Opportunity ID
  final String opportunityTitle; // Opportunity Title
  final DateTime createdAt;      // Creation Timestamp

  FavoriteModel({
    required this.id,
    required this.studentId,
    required this.companyId,
    required this.companyName,
    required this.companyLogo,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.createdAt,
  });

  factory FavoriteModel.fromMap(Map<String, dynamic> data, String docId) {
    return FavoriteModel(
      id: docId,
      studentId: data['studentId'] ?? '',
      companyId: data['companyId'] ?? '',
      companyName: data['companyName'] ?? '',
      companyLogo: data['companyLogo'] ?? '',
      opportunityId: data['opportunityId'] ?? '',
      opportunityTitle: data['opportunityTitle'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'companyId': companyId,
      'companyName': companyName,
      'companyLogo': companyLogo,
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'createdAt': createdAt,
    };
  }
}