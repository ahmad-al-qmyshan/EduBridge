import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsController extends GetxController {
  // Initialize with the app's current theme state to ensure sync on startup.
  final RxBool isDarkMode = (Get.isDarkMode).obs;

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    // Use changeThemeMode to correctly switch between your predefined AppThemes.
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  void toggleLocale() {
    final newLocale = Get.locale?.languageCode == 'ar'
        ? const Locale('en', 'US')
        : const Locale('ar', 'SA');
    Get.updateLocale(newLocale);
  }
}