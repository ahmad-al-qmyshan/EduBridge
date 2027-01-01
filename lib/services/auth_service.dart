import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../core/firestore_collections.dart';
import '../core/password_policy.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // الحل للسطر 11: استخدام الكود المناسب للإصدار الجديد
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  // تسجيل طالب جديد
  Future<bool> registerStudent({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String university,
    required String major,
    required double gpa,
  }) async {
    if (!PasswordPolicy.isValid(password)) return false;
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      User? user = result.user;

      if (user != null) {
        await user.sendEmailVerification();
        await _db.collection(FirestoreCollections.students).doc(user.uid).set({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'university': university,
          'major': major,
          'gpa': gpa,
          'role': 'student',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Registration error: $e");
      return false;
    }
  }

  // تسجيل الدخول عبر قوقل (تم تصحيح accessToken و idToken)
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
      return result.user;
    } catch (e) {
      debugPrint("Google sign-in error: $e");
      return null;
    }
  }
}