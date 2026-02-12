import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // جلب بيانات المستخدم لمعرفة نوعه (طالب أم شركة)
  Future<DocumentSnapshot> getUserData(String uid, String collection) {
    return _db.collection(collection).doc(uid).get();
  }

  // إضافة فرصة تدريبية جديدة
  Future<void> addOpportunity(Map<String, dynamic> data) {
    return _db.collection('opportunities').add(data);
  }
}