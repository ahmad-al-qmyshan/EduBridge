import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunityModel {
  final String id;
  final String title;
  final String companyId;
  final String companyName;
  final String location;
  final String region;
  final String type;
  final String duration;
  final String salary;
  final String major;
  final String description;
  final String requirements;
  final DateTime? createdAt;
  final bool isActive;

  OpportunityModel({
    required this.id,
    required this.title,
    required this.companyId,
    required this.companyName,
    required this.location,
    required this.region,
    required this.type,
    required this.duration,
    required this.salary,
    required this.major,
    required this.description,
    required this.requirements,
    this.createdAt,
    this.isActive = true,
  });

  factory OpportunityModel.fromMap(Map<String, dynamic> map, String documentId) {
    String requirementsString;
    if (map['requirements'] is List) {
      requirementsString = (map['requirements'] as List).join('\n• ');
      if (requirementsString.isNotEmpty) {
        requirementsString = '• $requirementsString';
      }
    } else {
      requirementsString = map['requirements']?.toString() ?? '';
    }

    return OpportunityModel(
      id: documentId,
      title: map['title']?.toString() ?? '',
      companyId: map['companyId']?.toString() ?? '',
      companyName: map['companyName']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
      region: map['region']?.toString() ?? '',
      type: map['type']?.toString() ?? '',
      duration: map['duration']?.toString() ?? '',
      salary: map['salary']?.toString() ?? 'Not specified',
      major: map['major']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      requirements: requirementsString,
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate() 
          : null,
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'companyId': companyId,
      'companyName': companyName,
      'location': location,
      'region': region,
      'type': type,
      'duration': duration,
      'salary': salary,
      'major': major,
      'description': description,
      'requirements': requirements,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'isActive': isActive,
    };
  }
}