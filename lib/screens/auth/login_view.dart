import 'login_controller.dart';
import 'forgot_password_screen.dart';
import 'signup_company_screen.dart';
import 'signup_instructor_screen.dart';
import 'signup_student_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the controller
    final LoginController controller = Get.put(LoginController());
    final theme = Theme.of(context);

    // Centralized InputDecoration to strictly enforce standard rounded corners
    InputDecoration _inputDecoration(String label, IconData icon, ThemeData theme) {
      return InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary),
        filled: true,
        fillColor: theme.brightness == Brightness.light ? const Color(0xFFF5F5F5) : const Color(0xFF2A2A2A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.colorScheme.primary),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Icon(Icons.school_outlined,
                    size: 80, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  'welcome_title'.tr,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'login_to_continue'.tr,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 40),

                // Dropdown Role Selector
                _buildRoleSelector(controller, theme),
                const SizedBox(height: 24),

                // Email Field
                TextFormField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration('email'.tr, Icons.email_outlined, theme),
                ),
                const SizedBox(height: 16),

                // Password Field
                Obx(() => TextFormField(
                      controller: controller.passwordController,
                      obscureText: controller.obscurePassword.value,
                      decoration: _inputDecoration('password'.tr, Icons.lock_outline, theme).copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.obscurePassword.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: controller.togglePasswordVisibility,
                        ),
                      ),
                    )),
                
                // Forgot Password
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => Get.to(() => const ForgotPasswordScreen()),
                    child: Text(
                      'forgot_password'.tr,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Login Button
                Obx(() => SizedBox(
                      child: ElevatedButton(
                        onPressed:
                            controller.isLoading.value ? null : controller.loginUser,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Pill shape
                        ),
                        child: controller.isLoading.value
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text('login'.tr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    )),
                const SizedBox(height: 24),

                // Footer actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('dont_have_account'.tr, style: TextStyle(color: Colors.grey[600])),
                    GestureDetector(
                      onTap: () => _showRoleSelection(context, theme),
                      child: Text(
                        'register_now'.tr,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  void _showRoleSelection(BuildContext context, ThemeData theme) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('select_your_role'.tr, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('join_as'.tr, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.school_outlined),
              label: Text('i_am_student'.tr),
              onPressed: () { Get.back(); Get.to(() => const SignupStudentScreen()); },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.business_center_outlined),
              label: Text('i_am_company'.tr),
              onPressed: () { Get.back(); Get.to(() => const SignupCompanyScreen()); },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.supervised_user_circle_outlined),
              label: Text('i_am_instructor'.tr),
              onPressed: () { Get.back(); Get.to(() => const SignupInstructorScreen()); },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Dropdown-based role selector matching standard input aesthetics
  Widget _buildRoleSelector(LoginController controller, ThemeData theme) {
    return Obx(
      () => DropdownButtonFormField<UserRole>(
        value: controller.selectedRole.value,
        onChanged: (val) {
          if (val != null) controller.selectRole(val);
        },
        decoration: InputDecoration(
          labelText: 'select_your_role'.tr,
          prefixIcon: Icon(Icons.person_pin_outlined, color: theme.colorScheme.primary),
          filled: true,
          fillColor: theme.brightness == Brightness.light ? const Color(0xFFF5F5F5) : const Color(0xFF2A2A2A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        items: [
          DropdownMenuItem(value: UserRole.student, child: Text('i_am_student'.tr)),
          DropdownMenuItem(value: UserRole.company, child: Text('i_am_company'.tr)),
          DropdownMenuItem(value: UserRole.instructor, child: Text('i_am_instructor'.tr)),
        ],
      ),
    );
  }
}