import 'package:cloud_firestore/cloud_firestore.dart';

/// Canonical Firestore collections, with legacy names kept only for
/// backwards-compatible profile reads. New writes must use the canonical
/// constants below so an account is never split across collections.
class FirestoreCollections {
  FirestoreCollections._();

  static const students = 'Students';
  static const companies = 'Companies';
  static const instructors = 'Instructors';
  static const opportunities = 'Opportunities';
  static const applications = 'Applications';
  static const instructorRequests = 'InstructorRequests';
  static const notifications = 'Notifications';
  static const messages = 'Messages';
  static const reviews = 'Reviews';

  static const studentProfiles = [students, 'StudentModel', 'students'];
  static const companyProfiles = [companies, 'CompanyModel', 'companies'];
  static const instructorProfiles = [instructors, 'InstructorModel'];

  /// Returns the first existing profile document, checking the canonical
  /// collection before legacy collections.
  static Future<DocumentSnapshot<Map<String, dynamic>>?> firstExistingProfile(
    FirebaseFirestore firestore,
    List<String> collections,
    String uid,
  ) async {
    for (final collection in collections) {
      final doc = await firestore.collection(collection).doc(uid).get();
      if (doc.exists) return doc;
    }
    return null;
  }
}
