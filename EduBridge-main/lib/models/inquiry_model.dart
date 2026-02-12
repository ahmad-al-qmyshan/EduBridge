class InquiryModel {
  final String id;
  final String studentId;
  final String companyId;
  final String subject;     // موضوع الاستفسار
  final String message;     // نص الرسالة من الطالب
  final String? response;   // رد الشركة (يكون Null في البداية)
  final String status;      // (مفتوح، تم الرد، مغلق)
  final DateTime createdAt;

  InquiryModel({
    required this.id,
    required this.studentId,
    required this.companyId,
    required this.subject,
    required this.message,
    this.response,
    this.status = 'مفتوح',
    required this.createdAt,
  });
  
  // دالة تحويل الخريطة والقوالب كما فعلنا سابقاً...
}