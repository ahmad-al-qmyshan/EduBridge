import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_controller.dart';
import '../../models/student_model.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Personal Information", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildEditField("First Name", controller.firstNameController, theme),
            _buildEditField("Father Name", controller.fatherNameController, theme),
            _buildEditField("Last Name", controller.lastNameController, theme),
            _buildEditField("Phone Number", controller.phoneController, theme, keyboardType: TextInputType.phone),
            
            const SizedBox(height: 20),
            Text("Academic Information", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildEditField("University", controller.universityController, theme),
            _buildEditField("University Name (For Display)", controller.universityNameController, theme),
            _buildEditField("Major", controller.majorController, theme),
            _buildEditField("GPA", controller.gpaController, theme, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            
            const SizedBox(height: 20),
            Text("About Me", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildEditField("Write a short bio...", controller.aboutController, theme, maxLines: 4),
            
            const SizedBox(height: 20),
            Text("Professional Links", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildEditField("LinkedIn URL", controller.linkedInController, theme, keyboardType: TextInputType.url),
            _buildEditField("CV URL", controller.cvController, theme, keyboardType: TextInputType.url),
            
            const SizedBox(height: 20),
            Text("Training Status", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildAvailabilityDropdown(controller, theme),

            const SizedBox(height: 24),
            Text("Skills", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildDynamicSkillsList(controller, theme),
            
            const SizedBox(height: 40),
            Obx(
              () => ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6D28D9),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size.fromHeight(55),
                ),
                onPressed: controller.isSaving.value ? null : controller.saveEditedProfile,
                child: controller.isSaving.value
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text("Save Changes", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityDropdown(ProfileController controller, ThemeData theme) {
    return Obx(() => DropdownButtonFormField<bool>(
      value: controller.isAvailableEdit.value,
      onChanged: (val) {
        if (val != null) controller.isAvailableEdit.value = val;
      },
      items: const [
        DropdownMenuItem(value: true, child: Text('Looking for training')),
        DropdownMenuItem(value: false, child: Text('Currently training')),
      ],
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6D28D9)),
        ),
        filled: true,
        fillColor: theme.cardColor,
      ),
    ));
  }

  Widget _buildDynamicSkillsList(ProfileController controller, ThemeData theme) {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...controller.skillControllers.asMap().entries.map((entry) {
          int idx = entry.key;
          TextEditingController c = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildEditField("Skill ${idx + 1}", c, theme, showBottomPadding: false)),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => controller.removeSkillField(idx),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        TextButton.icon(
          onPressed: controller.addSkillField,
          icon: const Icon(Icons.add_circle_outline, color: Color(0xFF6D28D9)),
          label: const Text("Add Skill", style: TextStyle(color: Color(0xFF6D28D9), fontWeight: FontWeight.bold)),
        ),
      ],
    ));
  }

  Widget _buildEditField(String label, TextEditingController controller, ThemeData theme, {TextInputType keyboardType = TextInputType.text, int maxLines = 1, bool showBottomPadding = true}) {
    return Padding(
      padding: EdgeInsets.only(bottom: showBottomPadding ? 16 : 0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6D28D9)),
          ),
          filled: true,
          fillColor: theme.cardColor,
        ),
      ),
    );
  }
}
