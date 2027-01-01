import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationModel {
  final String id;
  final String opportunityId; // لربط الطلب بالفرصة
  final String studentId;     // لربط الطلب بالطالب
  final String companyId;     // لسهولة فلترة الطلبات لكل شركة
  final String status;        // (قيد الانتظار، مقبول، مرفوض، تمت المقابلة)
  final DateTime appliedDate; // تاريخ التقديم
  final String cvUrl;         // رابط السيرة الذاتية وقت التقديم
  
  // إضافات "الليدر" للتميز:
  final String? rejectionReason; // سبب الرفض (اختياري)
  final String? studentName;     // لتسريع العرض دون الحاجة لجلب بيانات الطالب كاملة
  final String? opportunityTitle; // ليعرف الطالب عن أي فرصة هذا الطلب

  ApplicationModel({
    required this.id,
    required this.opportunityId,
    required this.studentId,
    required this.companyId,
    required this.status,
    required this.appliedDate,
    required this.cvUrl,
    this.rejectionReason,
    this.studentName,
    this.opportunityTitle,
  });

  // من Firestore إلى Model
  factory ApplicationModel.fromMap(Map<String, dynamic> data, String docId) {
    return ApplicationModel(
      id: docId,
      opportunityId: data['opportunityId'] ?? '',
      studentId: data['studentId'] ?? '',
      companyId: data['companyId'] ?? '',
      status: data['status'] ?? 'Pending',
      appliedDate: ((data['appliedDate'] ?? data['appliedAt']) as Timestamp?)?.toDate() ?? DateTime.now(),
      cvUrl: data['cvUrl'] ?? '',
      rejectionReason: data['rejectionReason'],
      studentName: data['studentName'],
      opportunityTitle: data['opportunityTitle'],
    );
  }

  // من Model إلى Firestore
  Map<String, dynamic> toMap() {
    return {
      'opportunityId': opportunityId,
      'studentId': studentId,
      'companyId': companyId,
      'status': status,
      'appliedDate': appliedDate,
      'cvUrl': cvUrl,
      'rejectionReason': rejectionReason,
      'studentName': studentName,
      'opportunityTitle': opportunityTitle,
    };
  }
}