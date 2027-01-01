import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_controller.dart';
import '../../models/student_model.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('profile'.tr),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              controller.initEditData();
              Get.to(() => const EditProfileScreen());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
        }

        final student = controller.currentStudent.value;
        if (student == null) {
          return const Center(child: Text("No profile data found."));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(theme, student),
              const SizedBox(height: 24),
              _buildActionButtons(theme, student, controller),
              const SizedBox(height: 24),
              _buildStatsRow(theme, student),
              const SizedBox(height: 24),
              _buildAboutSection(theme, student),
              const SizedBox(height: 24),
              _buildContactSection(theme, student),
              const SizedBox(height: 24),
              _buildSkillsSection(theme, student),
              const SizedBox(height: 24),
              _buildProgressSection(theme, controller),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: controller.logout,
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: Text('logout'.tr, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(ThemeData theme, StudentModel student) {
    return Column(
      children: [
        Text(
          student.fullName,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          student.major,
          style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF6D28D9)),
        ),
        const SizedBox(height: 4),
        Text(
          student.university,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ThemeData theme, StudentModel student, ProfileController controller) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => controller.launchProfileUrl(student.linkedInUrl, "LinkedIn Profile"),
            icon: const Icon(Icons.link, size: 20),
            label: Text('linkedin_profile'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6D28D9),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => controller.launchProfileUrl(student.cvUrl, "CV Link"),
            icon: const Icon(Icons.description_outlined, size: 20),
            label: Text('cv_link'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6D28D9),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(ThemeData theme, StudentModel student) {
    String statusText = student.isAvailable ? 'searching_for_internship'.tr : 'accepted_students'.tr;
    return Row(
      children: [
        _buildStatCard(theme, student.gpa.toStringAsFixed(2), 'gpa'.tr),
        const SizedBox(width: 12),
        _buildStatCard(theme, student.universityName, 'university'.tr),
        const SizedBox(width: 12),
        _buildStatCard(theme, statusText, 'status'.tr),
      ],
    );
  }

  Widget _buildStatCard(ThemeData theme, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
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
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value.isEmpty ? '-' : value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(ThemeData theme, {required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildAboutSection(ThemeData theme, StudentModel student) {
    return _buildSection(
      theme,
      title: 'about'.tr,
      child: Text(student.about.isNotEmpty ? student.about : 'about_not_updated'.tr, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600], height: 1.5)),
    );
  }

  Widget _buildContactSection(ThemeData theme, StudentModel student) {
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
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(student.email),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: Text(student.phone.isNotEmpty ? student.phone : 'Not provided'),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection(ThemeData theme, StudentModel student) {
    return _buildSection(
      theme,
      title: 'skills'.tr,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: student.skills.isEmpty 
          ? [Text('skills_not_updated'.tr, style: const TextStyle(color: Colors.grey))]
          : student.skills.map((skill) => Chip(
          label: Text(skill),
          backgroundColor: const Color(0xFF6D28D9).withOpacity(0.1),
          labelStyle: const TextStyle(color: Color(0xFF6D28D9), fontWeight: FontWeight.w600),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        )).toList(),
      ),
    );
  }

  Widget _buildProgressSection(ThemeData theme, ProfileController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
                Text('profile_completion'.tr, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              Obx(() => Text("${controller.calculatedCompleteness.value}%", style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF6D28D9), fontWeight: FontWeight.bold))),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Obx(() => LinearProgressIndicator(
              value: controller.calculatedCompleteness.value / 100,
              minHeight: 8,
              backgroundColor: theme.dividerColor.withOpacity(0.1),
              color: const Color(0xFF6D28D9),
            )),
          ),
          const SizedBox(height: 8),
          Text(
            "Complete your profile to stand out to companies.",
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}