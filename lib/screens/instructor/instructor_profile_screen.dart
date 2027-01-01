import 'package:edubridge/screens/instructor/instructor_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import 'edit_instructor_profile_screen.dart';

class InstructorProfileScreen extends StatelessWidget {
  const InstructorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorProfileController());
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('profile'.tr),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language_outlined),
            onPressed: settingsController.toggleLocale,
          ),
          Obx(() => IconButton(
                icon: Icon(
                  settingsController.isDarkMode.value
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                onPressed: settingsController.toggleTheme,
              )),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Get.to(() => const EditInstructorProfileScreen());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF6D28D9)));
        }

        final data = controller.instructorData.value;
        if (data == null) {
          return const Center(child: Text("Instructor data not found."));
        }

        final String name = data.fullName.isNotEmpty ? data.fullName : 'Unknown Instructor';
        final String email = data.email.isNotEmpty ? data.email : 'not_specified'.tr;
        final String major = data.major.isNotEmpty ? data.major : 'not_specified'.tr;
        final String department = data.department.isNotEmpty ? data.department : 'not_specified'.tr;
        final String phone = data.phone.isNotEmpty ? data.phone : 'not_specified'.tr;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              _buildHeader(theme, name, department),
              const SizedBox(height: 32),
              _buildInfoSection(theme, email, major, department, phone),
              const SizedBox(height: 40),
              
              OutlinedButton.icon(
                onPressed: controller.logout,
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: Text(
                  'logout'.tr,
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size.fromHeight(55),
                ),
              ),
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
          backgroundColor: const Color(0xFF6D28D9).withOpacity(0.1),
          child: const Icon(Icons.person_outline, size: 50, color: Color(0xFF6D28D9)),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          department,
          style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF6D28D9)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInfoSection(ThemeData theme, String email, String major, String department, String phone) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoTile(theme, Icons.email_outlined, 'email'.tr, email),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
          _buildInfoTile(theme, Icons.school_outlined, 'major'.tr, major),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
          _buildInfoTile(theme, Icons.account_balance_outlined, 'department'.tr, department),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
          _buildInfoTile(theme, Icons.phone_outlined, 'phone_number'.tr, phone, isLtr: true),
        ],
      ),
    );
  }

  Widget _buildInfoTile(ThemeData theme, IconData icon, String title, String value, {bool isLtr = false}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF6D28D9).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF6D28D9), size: 20),
      ),
      title: Text(title, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
      subtitle: Text(
        value,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        textDirection: isLtr ? TextDirection.ltr : null,
      ),
    );
  }
}