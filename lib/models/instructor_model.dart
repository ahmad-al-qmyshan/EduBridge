class InstructorModel {
  final String id;
  final String firstName;
  final String fatherName;
  final String lastName;
  final String university;
  final String academicId;
  final String email;
  final String phone;

  InstructorModel({
    required this.id,
    required this.firstName,
    required this.fatherName,
    required this.lastName,
    required this.university,
    required this.academicId,
    required this.email,
    required this.phone,
  });

  factory InstructorModel.fromMap(Map<String, dynamic> data, String documentId) {
    return InstructorModel(
      id: documentId,
      firstName: data['firstName'] ?? '',
      fatherName: data['fatherName'] ?? '',
      lastName: data['lastName'] ?? '',
      university: data['university'] ?? '',
      academicId: data['academicId'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'fatherName': fatherName,
      'lastName': lastName,
      'university': university,
      'academicId': academicId,
      'email': email,
      'phone': phone,
    };
  }
}