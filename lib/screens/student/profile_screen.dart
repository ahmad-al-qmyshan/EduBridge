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
              _buildEducationSection(theme, student),
              const SizedBox(height: 24),
              _buildSkillsSection(theme, student),
              const SizedBox(height: 24),
              _buildProgressSection(theme, controller),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: controller.logout,
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text("Logout", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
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
          style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF2196F3)),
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
            label: const Text("LinkedIn Profile"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => controller.launchProfileUrl(student.cvUrl, "CV Link"),
            icon: const Icon(Icons.description_outlined, size: 20),
            label: const Text("CV Link"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(ThemeData theme, StudentModel student) {
    String statusText = student.isAvailable ? 'Looking for training' : 'Currently training';
    return Row(
      children: [
        _buildStatCard(theme, student.gpa.toStringAsFixed(2), "GPA"),
        const SizedBox(width: 12),
        _buildStatCard(theme, student.universityName, "University"),
        const SizedBox(width: 12),
        _buildStatCard(theme, statusText, "Status"),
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
      title: "About",
      child: Text(student.about.isNotEmpty ? student.about : 'No about details provided.', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600], height: 1.5)),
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

  Widget _buildEducationSection(ThemeData theme, StudentModel student) {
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
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school_outlined, color: Color(0xFF2196F3)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(student.major, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                Text(student.university, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
              ]),
            )
          ]),
          const Divider(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Row(children: [
              const Icon(Icons.trending_up, color: Colors.grey, size: 16),
              const SizedBox(width: 6),
              Text("GPA: ${student.gpa}", style: theme.textTheme.bodySmall),
            ]),
            Row(children: [
              const Icon(Icons.calendar_today_outlined, color: Colors.grey, size: 16),
              const SizedBox(width: 6),
              Text("Grad. ${student.graduationYear}", style: theme.textTheme.bodySmall),
            ]),
          ]),
        ],
      ),
    );
  }

  Widget _buildSkillsSection(ThemeData theme, StudentModel student) {
    return _buildSection(
      theme,
      title: "Skills",
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: student.skills.isEmpty 
          ? [const Text('No skills listed.')]
          : student.skills.map((skill) => Chip(
          label: Text(skill),
          backgroundColor: const Color(0xFF2196F3).withOpacity(0.1),
          labelStyle: const TextStyle(color: Color(0xFF2196F3), fontWeight: FontWeight.w600),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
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
              Text("Profile Completeness", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              Obx(() => Text("${controller.calculatedCompleteness.value}%", style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF2196F3), fontWeight: FontWeight.bold))),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Obx(() => LinearProgressIndicator(
              value: controller.calculatedCompleteness.value / 100,
              minHeight: 8,
              backgroundColor: theme.dividerColor.withOpacity(0.1),
              color: const Color(0xFF2196F3),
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