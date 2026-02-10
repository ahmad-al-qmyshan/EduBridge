class StudentModel {
  final String id;
  final String firstName;
  final String fatherName;
  final String lastName;
  final String major;        // التخصص
  final String university;   // الجامعة
  final double gpa;          // المعدل
  final String cvUrl;        // رابط السيرة الذاتية (Firebase Storage)
  
  // معلومات إضافية مهمة اقترحها لك:
  final String email;        // ضروري للتواصل
  final String phone;        // لتواصل الشركات معه
  final String city;         // لتحديد الفرص القريبة منه
  final List<String> skills; // المهارات (مثلاً: Flutter, Python)

  StudentModel({
    required this.id,
    required this.firstName,
    required this.fatherName,
    required this.lastName,
    required this.major,
    required this.university,
    required this.gpa,
    required this.cvUrl,
    required this.email,
    required this.phone,
    required this.city,
    this.skills = const [],
  });

  // دالة لتحويل البيانات القادمة من Firestore (Map) إلى كائن (Model)
  factory StudentModel.fromMap(Map<String, dynamic> data, String documentId) {
    return StudentModel(
      id: documentId,
      firstName: data['firstName'] ?? '',
      fatherName: data['fatherName'] ?? '',
      lastName: data['lastName'] ?? '',
      major: data['major'] ?? '',
      university: data['university'] ?? '',
      gpa: (data['gpa'] ?? 0.0).toDouble(),
      cvUrl: data['cvUrl'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      city: data['city'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
    );
  }

  // دالة لتحويل الكائن إلى Map عند الرغبة في الحفظ في Firestore
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'fatherName': fatherName,
      'lastName': lastName,
      'major': major,
      'university': university,
      'gpa': gpa,
      'cvUrl': cvUrl,
      'email': email,
      'phone': phone,
      'city': city,
      'skills': skills,
    };
  }

  // دالة اختيارية لدمج الاسم كاملاً
  String get fullName => '$firstName $fatherName $lastName';
}