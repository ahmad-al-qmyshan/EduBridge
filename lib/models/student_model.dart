class StudentModel {
  final String id;
  final String firstName;
  final String fatherName;
  final String lastName;
  final String major;        // التخصص
  final String university;   // الجامعة
  final String universityName; // اسم الجامعة للعرض
  final double gpa;          // المعدل
  final String email;        // ضروري للتواصل
  final String phone;        // لتواصل الشركات معه
  final bool isProfileComplete; // حالة اكتمال الملف
  final bool isAvailable;       // هل الطالب متاح للفرص

  // New fields for detailed profile
  final String about;
  final String graduationYear;
  final List<String> skills;
  final String linkedInUrl;
  final String cvUrl; 
  final int profileCompleteness;
  final String? instructorId; // Relational tracking for Instructor

  StudentModel({
    required this.id,
    required this.firstName,
    required this.fatherName,
    required this.lastName,
    required this.major,
    required this.university,
    required this.universityName,
    required this.gpa,
    required this.email,
    required this.phone,
    required this.isProfileComplete,
    this.isAvailable = true,
    this.about = '',
    this.graduationYear = '',
    this.skills = const [],
    this.linkedInUrl = '',
    this.cvUrl = '',
    this.profileCompleteness = 0,
    this.instructorId,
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
      universityName: data['universityName'] ?? data['university'] ?? '', // Fallback to university
      gpa: (data['gpa'] ?? 0.0).toDouble(),
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      isProfileComplete: data['isProfileComplete'] ?? false,
      isAvailable: data['isAvailable'] ?? true,
      // New fields
      about: data['about']?.toString() ?? '',
      graduationYear: data['graduationYear']?.toString() ?? '',
      skills: data['skills'] is List ? List<String>.from(data['skills']) : [],
      linkedInUrl: data['linkedInUrl']?.toString() ?? '',
      cvUrl: data['cvUrl']?.toString() ?? data['resumeUrl']?.toString() ?? '', 
      profileCompleteness: (data['profileCompleteness'] ?? 0).toInt(),
      instructorId: data['instructorId']?.toString(),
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
      'universityName': universityName,
      'gpa': gpa,
      'email': email,
      'phone': phone,
      'isProfileComplete': isProfileComplete,
      'isAvailable': isAvailable,
      // New fields
      'about': about,
      'graduationYear': graduationYear,
      'skills': skills,
      'linkedInUrl': linkedInUrl,
      'cvUrl': cvUrl,
      'profileCompleteness': profileCompleteness,
      'instructorId': instructorId,
    };
  }

  // دالة اختيارية لدمج الاسم كاملاً
  String get fullName => '$firstName $fatherName $lastName';
}