class InstructorModel {
  // Instructor fields based on schema
  final String id;
  final String firstName;
  final String fatherName;
  final String lastName;
  final String email;
  final String major;
  final String department;
  final String phone;

  InstructorModel({
    required this.id,
    required this.firstName,
    required this.fatherName,
    required this.lastName,
    required this.email,
    required this.major,
    required this.department,
    required this.phone,
  });

  factory InstructorModel.fromMap(Map<String, dynamic> map, String documentId) {
    return InstructorModel(
      id: documentId,
      firstName: map['firstName'] ?? '',
      fatherName: map['fatherName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      major: map['major'] ?? '',
      department: map['department'] ?? '',
      phone: map['phone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'fatherName': fatherName,
      'lastName': lastName,
      'fullName': fullName, // Saved for quick display/queries
      'email': email,
      'major': major,
      'department': department,
      'phone': phone,
    };
  }

  String get fullName => '$firstName $fatherName $lastName'.trim();
  // Fallback getter to maintain UI compatibility with existing screens 
  String get name => fullName; 
}