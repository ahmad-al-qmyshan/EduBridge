import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DummyDataSeeder {
  static Future<void> seedDatabase() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      debugPrint('--- Starting Database Seeding ---');

      // ==========================================
      // 1. Seed Companies
      // ==========================================
      final List<Map<String, dynamic>> companies = [
        {
          'id': 'comp_dummy_001',
          'registrationNumber': '1010123456',
          'name': 'Tech Visionaries SA',
          'city': 'Riyadh',
          'email': 'hr@techvisionaries.sa',
          'sector': 'Information Technology',
          'googleMapsUrl': 'https://maps.google.com/?q=24.7136,46.6753',
          // Additional fields matching your CompanyModel
          'description': 'A leading software development firm specializing in mobile apps.',
          'rating': 4.8,
          'reviewsCount': 24,
          'logoUrl': '',
          'websiteUrl': 'https://techvisionaries.sa',
          'isVerified': true,
        },
        {
          'id': 'comp_dummy_002',
          'registrationNumber': '1010654321',
          'name': 'Pioneer Engineering Group',
          'city': 'Dammam',
          'email': 'careers@pioneereng.sa',
          'sector': 'Engineering',
          'googleMapsUrl': 'https://maps.google.com/?q=26.4207,50.0888',
          'description': 'Top-tier engineering consultancy and project management.',
          'rating': 4.5,
          'reviewsCount': 15,
          'logoUrl': '',
          'websiteUrl': 'https://pioneereng.sa',
          'isVerified': true,
        }
      ];

      for (var company in companies) {
        await firestore.collection('Companies').doc(company['id']).set(company);
      }
      debugPrint('✅ Successfully seeded 2 documents in Companies collection.');

      // ==========================================
      // 2. Seed Students (Using 'StudentModel' collection to match your auth logic)
      // ==========================================
      final List<Map<String, dynamic>> students = [
        {
          'id': 'stud_dummy_001',
          'firstName': 'Faisal',
          'fatherName': 'Abdullah',
          'lastName': 'Al-Qahtani',
          'university': 'King Saud University',
          'major': 'Computer Science & IT',
          'gpa': 4.75,
          'phone': '0501234567',
          'email': 'faisal.qahtani@student.ksu.edu.sa',
          'isAvailable': true,
          'isProfileComplete': true,
          'cvUrl': '',
        },
        {
          'id': 'stud_dummy_002',
          'firstName': 'Sara',
          'fatherName': 'Khalid',
          'lastName': 'Al-Dosari',
          'university': 'King Fahd University',
          'major': 'Engineering & Architecture',
          'gpa': 3.90,
          'phone': '0557654321',
          'email': 'sara.dosari@student.kfupm.edu.sa',
          'isAvailable': true,
          'isProfileComplete': true,
          'cvUrl': '',
        }
      ];

      for (var student in students) {
        await firestore.collection('StudentModel').doc(student['id']).set(student);
      }
      debugPrint('✅ Successfully seeded 2 documents in StudentModel collection.');

      // ==========================================
      // 3. Seed Opportunities
      // ==========================================
      final List<Map<String, dynamic>> opportunities = [
        _buildOpportunityData('opp_dummy_001', 'comp_dummy_001', 'Tech Visionaries SA', 'Flutter Developer Intern', 'Riyadh', 'Computer Science & IT', 'Summer Internship', true, ['Dart', 'Flutter Framework', 'Firebase integration']),
        _buildOpportunityData('opp_dummy_002', 'comp_dummy_001', 'Tech Visionaries SA', 'UI/UX Designer Co-op', 'Riyadh', 'Computer Science & IT', 'Cooperative Training', true, ['Figma', 'Prototyping', 'User Research']),
        _buildOpportunityData('opp_dummy_003', 'comp_dummy_002', 'Pioneer Engineering Group', 'Civil Engineering Intern', 'Eastern', 'Engineering & Architecture', 'Summer Internship', false, ['AutoCAD', 'Structural Analysis', 'Project Planning']),
        _buildOpportunityData('opp_dummy_004', 'comp_dummy_002', 'Pioneer Engineering Group', 'Project Management Trainee', 'Eastern', 'Business & Administration', 'Cooperative Training', true, ['Agile Methodologies', 'Risk Management', 'Microsoft Project']),
      ];

      for (var opp in opportunities) {
        await firestore.collection('Opportunities').doc(opp['id']).set(opp);
      }
      debugPrint('✅ Successfully seeded 4 documents in Opportunities collection.');

      debugPrint('--- Database Seeding Completed Successfully ---');
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to seed database: $e');
      debugPrint(stackTrace.toString());
    }
  }

  // Helper method to keep Opportunity mapping clean
  static Map<String, dynamic> _buildOpportunityData(
    String id, String companyId, String companyName, String title, 
    String region, String major, String type, bool isPaid, List<String> requirements
  ) {
    return {
      'id': id,
      'companyId': companyId,
      'companyName': companyName,
      'title': title,
      'description': 'We are looking for motivated students to join our $title program. You will work on real-world projects and gain invaluable industry experience.',
      'location': region == 'Eastern' ? 'Dammam' : 'Riyadh',
      'region': region,
      'type': type,
      'major': major,
      'duration': type == 'Summer Internship' ? '2 Months' : '6 Months',
      'salary': isPaid ? '3500 SAR' : 'Unpaid',
      'isPaid': isPaid, // Custom boolean per prompt
      'isActive': true, // Active status to show up in Student feeds
      'requirements': requirements, // Stored as array, handled gracefully by OpportunityModel.fromMap
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}