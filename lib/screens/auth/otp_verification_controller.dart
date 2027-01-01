import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OtpVerificationController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late String email;
  late String password;
  late String collectionPath;
  late Map<String, dynamic> userData;
  late String targetRoute;

  final otpControllers = List.generate(6, (_) => TextEditingController());
  final focusNodes = List.generate(6, (_) => FocusNode());

  final isLoading = false.obs;
  final resendTimer = 60.obs;
  Timer? _timer;
  String _generatedOtp = '';

  @override
  void onInit() {
    super.onInit();
    // استلام بيانات التسجيل من الشاشة السابقة
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    email = args['email'] ?? '';
    password = args['password'] ?? '';
    final requestedCollection = args['collectionPath'] ?? 'Students';
    collectionPath = const ['Students', 'Companies', 'Instructors']
            .contains(requestedCollection)
        ? requestedCollection
        : 'Students';
    userData = args['userData'] ?? {};
    targetRoute = args['targetRoute'] ?? '/welcome';

    sendOtp();
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
    super.onClose();
  }

  void startTimer() {
    resendTimer.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer.value > 0) {
        resendTimer.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> sendOtp() async {
    // توليد رمز مكون من 6 أرقام
    _generatedOtp = (Random.secure().nextInt(900000) + 100000).toString();
    
    // NOTE: no email provider is wired yet. Never print the OTP; this
    // screen must not be used in production until a real sender exists.
    debugPrint('OTP generated for verification (value withheld).');

    Get.snackbar('Success', 'otp_sent'.tr, backgroundColor: const Color(0xFF6D28D9), colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    startTimer();
  }

  Future<void> verifyOtp() async {
    String enteredOtp = otpControllers.map((c) => c.text).join();
    if (enteredOtp.length < 6) return;

    if (enteredOtp != _generatedOtp) {
      Get.snackbar('Error', 'invalid_otp'.tr, backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      isLoading.value = true;
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      
      String uid = userCred.user!.uid;
      userData['id'] = uid; // التأكد من حفظ الـ ID
      
      await _firestore.collection(collectionPath).doc(uid).set(userData);
      
      Get.offAllNamed(targetRoute);
      Get.snackbar('Success', 'otp_verified'.tr, backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'An error occurred', backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }
}