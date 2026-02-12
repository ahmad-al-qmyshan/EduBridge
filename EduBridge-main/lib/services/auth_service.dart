import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/student_model.dart'; // تأكد من المسار الصحيح

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // الحصول على المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  // تسجيل طالب جديد
  // نمرر المودل والبيانات الحساسة (الباسورد) منفصلة
  Future<String?> registerStudent({
    required String email,
    required String password,
    required StudentModel studentModel, // نمرر المودل جاهزاً
  }) async {
    try {
      // 1. إنشاء المستخدم في Authentication
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        // 2. تحديث الاسم في Auth (اختياري لكن مفيد)
        await user.updateDisplayName("${studentModel.firstName} ${studentModel.lastName}");
        
        // 3. حفظ بيانات الطالب التفصيلية في Firestore
        // نستخدم toMap() من المودل اللي بنيناه
        await _db.collection('students').doc(user.uid).set(studentModel.toMap());
        
        return null; // null يعني العملية نجحت بدون أخطاء
      }
      return "حدث خطأ غير معروف";
    } on FirebaseAuthException catch (e) {
      // معالجة الأخطاء الشائعة
      if (e.code == 'weak-password') return 'كلمة المرور ضعيفة';
      if (e.code == 'email-already-in-use') return 'البريد الإلكتروني مسجل مسبقاً';
      return e.message;
    } catch (e) {
      return "خطأ: $e";
    }
  }

  // تسجيل الدخول بالبريد
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // نجاح
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return 'مستخدم غير موجود';
      if (e.code == 'wrong-password') return 'كلمة المرور خاطئة';
      return 'تأكد من البريد وكلمة المرور';
    }
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  // تسجيل الدخول عبر قوقل
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      
      // هنا يجب التحقق: إذا كان مستخدم جديد، يجب إنشاء مستند له في Firestore
      // (يمكننا عمل ذلك لاحقاً في شاشة تكميل البيانات)
      
      return result.user;
    } catch (e) {
      print("Google Error: $e");
      return null;
    }
  }
}