import 'package:flutter/material.dart';
import 'package:get/get.dart';

// =============================================================================
// GetX Controller for Company Main Wrapper Navigation & Settings
// =============================================================================
class MainWrapperCompanyController extends GetxController {
  // Observable for the current active tab index
  final currentIndex = 0.obs;

  void changePage(int index) {
    currentIndex.value = index;
  }

  void toggleTheme() {
    if (Get.isDarkMode) {
      Get.changeThemeMode(ThemeMode.light);
    } else {
      Get.changeThemeMode(ThemeMode.dark);
    }
  }

  void toggleLanguage() {
    final isArabic = Get.locale?.languageCode == 'ar';
    final newLocale = isArabic ? const Locale('en', 'US') : const Locale('ar', 'SA');
    Get.updateLocale(newLocale);
  }
}