import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunityModel {
  final String id;
  final String companyId;      // لربط الفرصة بالشركة الأم (لجلب الموقع والشعار)
  final String title;          // مسمى الفرصة (مثلاً: مطور تطبيقات)
  final String description;    // وصف المهام
  final DateTime startDate;    // تاريخ المباشرة
  final DateTime deadline;     // آخر موعد للتقديم
  final int vacancies;         // عدد الطلاب المطلوبين (السعة)
  final List<String> requirements; // المهارات المطلوبة (Python, Flutter..)
  
  // إضافات "الليدر" لزيادة الاحترافية:
  final String type;           // نوع التدريب (صيفي، تعاوني CO-OP، عن بعد)
  final String status;         // حالة الفرصة (نشطة، مكتملة، ملغاة)
  final int appliedCount;      // عدد الطلاب الذين قدموا فعلياً (للمفاضلة)
  final List<String> benefits; // المميزات (مكافأة مالية، شهادة معتمدة)

  OpportunityModel({
    required this.id,
    required this.companyId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.deadline,
    required this.vacancies,
    required this.requirements,
    this.type = 'حضوري',
    this.status = 'active',
    this.appliedCount = 0,
    this.benefits = const [],
  });

  // من Firestore إلى Model
  factory OpportunityModel.fromMap(Map<String, dynamic> data, String docId) {
    return OpportunityModel(
      id: docId,
      companyId: data['companyId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      deadline: (data['deadline'] as Timestamp).toDate(),
      vacancies: data['vacancies'] ?? 1,
      requirements: List<String>.from(data['requirements'] ?? []),
      type: data['type'] ?? 'حضوري',
      status: data['status'] ?? 'active',
      appliedCount: data['appliedCount'] ?? 0,
      benefits: List<String>.from(data['benefits'] ?? []),
    );
  }

  // من Model إلى Firestore
  Map<String, dynamic> toMap() {
    return {
      'companyId': companyId,
      'title': title,
      'description': description,
      'startDate': startDate,
      'deadline': deadline,
      'vacancies': vacancies,
      'requirements': requirements,
      'type': type,
      'status': status,
      'appliedCount': appliedCount,
      'benefits': benefits,
    };
  }
}