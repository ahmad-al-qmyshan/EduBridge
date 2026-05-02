import 'package:edubridge/screens/instructor/instructor_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';

class InstructorProfileScreen extends StatelessWidget {
  const InstructorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorProfileController());
    // We use the global SettingsController for accurate theme/locale toggling
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('profile'.tr == 'profile' ? 'Profile' : 'profile'.tr),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
        }

        final data = controller.instructorData.value;
        if (data == null) {
          return const Center(child: Text("Instructor data not found."));
        }

        // Safely extract data, handling potential missing fields
        final String name = "${data['firstName'] ?? ''} ${data['lastName'] ?? ''}".trim();
        final String email = data['email'] ?? 'No email provided';
        final String department = data['department'] ?? data['faculty'] ?? data['university_faculty'] ?? 'Department not specified';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              _buildHeader(theme, name, department),
              const SizedBox(height: 32),
              _buildInfoSection(theme, email, department),
              const SizedBox(height: 40),
              _buildActionButtons(theme, controller, settingsController),
              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(ThemeData theme, String name, String department) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: const Color(0xFF2196F3).withOpacity(0.1),
          child: const Icon(Icons.person_outline, size: 50, color: Color(0xFF2196F3)),
        ),
        const SizedBox(height: 16),
        Text(
          name.isNotEmpty ? name : 'Unknown Instructor',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          department,
          style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF2196F3)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInfoSection(ThemeData theme, String email, String department) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildInfoTile(theme, Icons.email_outlined, 'email'.tr == 'email' ? 'Email' : 'email'.tr, email),
          const Divider(height: 1),
          _buildInfoTile(theme, Icons.account_balance_outlined, 'Department / Faculty', department),
        ],
      ),
    );
  }

  Widget _buildInfoTile(ThemeData theme, IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
      subtitle: Text(value.isNotEmpty ? value : 'Not provided', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildActionButtons(ThemeData theme, InstructorProfileController controller, SettingsController settingsController) {
    return Column(
      children: [
        _buildPillButton(
          icon: Icons.brightness_6_outlined,
          label: 'theme'.tr == 'theme' ? 'Toggle Theme' : 'theme'.tr,
          onPressed: settingsController.toggleTheme,
        ),
        const SizedBox(height: 16),
        _buildPillButton(
          icon: Icons.language_outlined,
          label: 'language'.tr == 'language' ? 'Toggle Language' : 'language'.tr,
          onPressed: settingsController.toggleLocale,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: controller.logout,
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          label: Text(
            'logout'.tr == 'logout' ? 'Logout' : 'logout'.tr,
            style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.redAccent),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            minimumSize: const Size.fromHeight(55),
          ),
        ),
      ],
    );
  }

  Widget _buildPillButton({required IconData icon, required String label, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 0,
      ),
    );
  }
}