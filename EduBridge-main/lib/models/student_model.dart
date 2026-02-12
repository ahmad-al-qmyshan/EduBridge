class StudentModel {
  String? uid; // معرف المستخدم في فايربيس
  final String firstName;
  final String fatherName;
  final String lastName;
  final String email;
  final String phone;
  final String university;
  final String gpaSystem; // 4, 5, or 100
  final double gpa;
  
  // حقول اختيارية (يتم تعبئتها لاحقاً في البروفايل)
  final String major; 
  final String city; 
  final String cvUrl;
  final List<String> skills;
  final String role; // دائماً 'student'

  StudentModel({
    this.uid,
    required this.firstName,
    required this.fatherName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.university,
    required this.gpaSystem,
    required this.gpa,
    this.major = '',
    this.city = '',
    this.cvUrl = '',
    this.skills = const [],
    this.role = 'student',
  });

  // تحويل من Map (قادم من Firebase) إلى Model
  factory StudentModel.fromMap(Map<String, dynamic> map, String uid) {
    return StudentModel(
      uid: uid,
      firstName: map['firstName'] ?? '',
      fatherName: map['fatherName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      university: map['university'] ?? '',
      gpaSystem: map['gpaSystem'] ?? '5',
      gpa: (map['gpa'] ?? 0.0).toDouble(),
      major: map['major'] ?? '',
      city: map['city'] ?? '',
      cvUrl: map['cvUrl'] ?? '',
      skills: List<String>.from(map['skills'] ?? []),
      role: map['role'] ?? 'student',
    );
  }

  // تحويل من Model إلى Map (للإرسال إلى Firebase)
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'fatherName': fatherName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'university': university,
      'gpaSystem': gpaSystem,
      'gpa': gpa,
      'major': major,
      'city': city,
      'cvUrl': cvUrl,
      'skills': skills,
      'role': role,
      'createdAt': DateTime.now().toIso8601String(), // لحفظ وقت التسجيل
    };
  }
  
  // خاصية لدمج الاسم كاملاً للعرض
  String get fullName => '$firstName $fatherName $lastName';
}