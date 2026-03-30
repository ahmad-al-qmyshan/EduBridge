import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/screens/auth/signup_student_screen.dart';
import 'package:edubridge/screens/auth/signup_company_screen.dart';
import 'package:edubridge/screens/auth/signup_instructor_screen.dart';
import 'package:edubridge/screens/auth/login_view.dart';import 'package:edubridge/controllers/settings_controller.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _showRoleSelectionBottomSheet(BuildContext context, ThemeData theme) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'select_your_role'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'join_as'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.school_outlined, color: Colors.white),
              label: Text('i_am_student'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () {
                Get.back(); // Close bottom sheet
                Get.to(() => const SignupStudentScreen());
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: Icon(Icons.business_center_outlined,
                  color: theme.colorScheme.primary),
              label: Text('i_am_company'.tr, style: TextStyle(color: theme.colorScheme.primary)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () {
                Get.back(); // Close bottom sheet
                Get.to(() => const SignupCompanyScreen());
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: Icon(Icons.supervised_user_circle_outlined,
                  color: theme.colorScheme.primary),
              label: Text('i_am_instructor'.tr, style: TextStyle(color: theme.colorScheme.primary)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () {
                Get.back(); // Close bottom sheet
                Get.to(() => const SignupInstructorScreen());
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Theme Toggle Button
          IconButton(
            icon: Icon(
              Get.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: theme.colorScheme.primary,
            ),
            onPressed: settingsController.toggleTheme,
          ),
          // Language Toggle Button
          IconButton(
            icon: Icon(
              Icons.language_outlined,
              color: theme.colorScheme.primary,
            ),
            onPressed: settingsController.toggleLocale,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // App Logo
                Icon(
                  Icons.school_rounded,
                  size: 120,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 24),
                
                // App Title
                Text(
                  'welcome_title'.tr,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Subtitle
                Text(
                  'welcome_subtitle'.tr,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 60),

                // Primary Login Button
                ElevatedButton(
                  onPressed: () => Get.to(() => const LoginView()),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30), // Pill Shape
                    ),
                  ),
                  child: Text('login'.tr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),

                // Secondary Sign Up Button
                OutlinedButton(
                  onPressed: () => _showRoleSelectionBottomSheet(context, theme),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30), // Pill Shape
                    ),
                  ),
                  child: Text('signup'.tr, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
