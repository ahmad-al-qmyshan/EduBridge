import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunityModel {
  final String id;
  final String title;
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

  OpportunityModel({
    required this.id,
    required this.title,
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
  });

  // تحويل البيانات القادمة من فايربيس إلى كائن داخل التطبيق
  factory OpportunityModel.fromMap(Map<String, dynamic> map, String documentId) {
    // Safely handle the 'requirements' field which might be a List from the seeder
    // or a String from manual entry.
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
    );
  }

  // تحويل البيانات من التطبيق إلى فايربيس
  Map<String, dynamic> toMap() {
    return {
      'title': title,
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
    };
  }
}