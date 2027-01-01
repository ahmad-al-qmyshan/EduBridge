import 'package:get/get.dart';

/// Single source of truth for EduBridge account passwords.
class PasswordPolicy {
  PasswordPolicy._();

  static bool isValid(String password) =>
      password.length >= 8 &&
      password.contains(RegExp(r'[A-Z]')) &&
      password.contains(RegExp(r'[a-z]')) &&
      password.contains(RegExp(r'[0-9]')) &&
      password.contains(RegExp(r'[^A-Za-z0-9]'));

  /// Five equally weighted requirements, including lowercase.
  static double strength(String password) {
    var score = 0.0;
    if (password.length >= 8) score += 0.2;
    if (password.contains(RegExp(r'[A-Z]'))) score += 0.2;
    if (password.contains(RegExp(r'[a-z]'))) score += 0.2;
    if (password.contains(RegExp(r'[0-9]'))) score += 0.2;
    if (password.contains(RegExp(r'[^A-Za-z0-9]'))) score += 0.2;
    return score;
  }

  static String? validator(String? value) =>
      value != null && isValid(value) ? null : 'password_requirements'.tr;
}
