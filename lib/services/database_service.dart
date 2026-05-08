import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';
import '../models/opportunity_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// إضافة مستند جديد إلى مجموعة (Collection) معينة
  /// إذا تم تمرير [docId] سيتم استخدامه كمعرف للمستند، وإلا سيتم توليد معرف تلقائي
  Future<void> addDocument({
    required String collectionPath,
    required Map<String, dynamic> data,
    String? docId,
  }) async {
    try {
      if (docId != null) {
        await _db.collection(collectionPath).doc(docId).set(data);
      } else {
        await _db.collection(collectionPath).add(data);
      }
    } catch (e) {
      throw Exception('خطأ أثناء إضافة البيانات: $e');
    }
  }

  /// جلب بيانات مستند معين باستخدام المعرف الخاص به
  Future<DocumentSnapshot> getDocument({
    required String collectionPath,
    required String docId,
  }) async {
    try {
      return await _db.collection(collectionPath).doc(docId).get();
    } catch (e) {
      throw Exception('خطأ أثناء جلب البيانات: $e');
    }
  }

  /// تحديث بيانات مستند موجود
  Future<void> updateDocument({
    required String collectionPath,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _db.collection(collectionPath).doc(docId).update(data);
    } catch (e) {
      throw Exception('خطأ أثناء تحديث البيانات: $e');
    }
  }

  // ==========================================
  // دوال خاصة بالنماذج (Models) لربطها بفايربيس
  // ==========================================

  /// 1. حفظ بيانات الطالب في كولكشن 'students'
  Future<void> saveStudent(StudentModel student) async {
    await addDocument(
      collectionPath: 'Students',
      data: student.toMap(),
      docId: student.id, // نستخدم UID الخاص بالمستخدم كمعرف للمستند
    );
  }

  /// 2. جلب بيانات الطالب وتحويلها إلى StudentModel
  Future<StudentModel?> getStudentData(String uid) async {
    try {
      DocumentSnapshot doc = await getDocument(collectionPath: 'Students', docId: uid);
      if (!doc.exists) {
        doc = await getDocument(collectionPath: 'StudentModel', docId: uid);
      }
      
      if (doc.exists && doc.data() != null) {
        return StudentModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('خطأ أثناء جلب بيانات الطالب: $e');
    }
  }

  /// 3. إضافة فرصة تدريبية جديدة في كولكشن 'opportunities'
  Future<void> addOpportunity(OpportunityModel opportunity) async {
    // لم نمرر docId ليقوم فايربيس بتوليد معرف عشوائي للفرصة
    await addDocument(
      collectionPath: 'Opportunities',
      data: opportunity.toMap(),
    );
  }
  
  /// 4. حذف فرصة تدريبية وتحديث حالة جميع الطلبات المرتبطة بها لتصبح 'Deleted'
  Future<void> deleteOpportunityWithApplications(String opportunityId) async {
    try {
      // 1. حذف الفرصة من مجموعة الفرص
      await _db.collection('Opportunities').doc(opportunityId).delete();

      // 2. البحث عن جميع الطلبات المرتبطة بهذه الفرصة
      final appsQuery = await _db.collection('Applications')
          .where('opportunityId', isEqualTo: opportunityId)
          .get();

      // 3. تحديث حالة جميع الطلبات دفعة واحدة باستخدام Batch
      if (appsQuery.docs.isNotEmpty) {
        WriteBatch batch = _db.batch();
        for (var doc in appsQuery.docs) {
          batch.update(doc.reference, {'status': 'Deleted'});
        }
        await batch.commit();
      }
    } catch (e) {
      throw Exception('خطأ أثناء حذف الفرصة وتحديث الطلبات: $e');
    }
  }

  // يمكنك إضافة saveCompany و getCompanyData لاحقاً بنفس الطريقة.
}