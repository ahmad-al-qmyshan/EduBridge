import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'edit_instructor_profile_controller.dart';

class EditInstructorProfileScreen extends StatelessWidget {
  const EditInstructorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditInstructorProfileController());
    final theme = Theme.of(context);
    const primaryColor = Color(0xFF6D28D9);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('edit_profile'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildEditField('first_name'.tr, controller.firstNameController, theme, primaryColor)),
                const SizedBox(width: 10),
                Expanded(child: _buildEditField('father_name'.tr, controller.fatherNameController, theme, primaryColor)),
                const SizedBox(width: 10),
                Expanded(child: _buildEditField('last_name'.tr, controller.lastNameController, theme, primaryColor)),
              ],
            ),
            _buildEditField('email'.tr, controller.emailController, theme, primaryColor, readOnly: true),
            _buildEditField('major'.tr, controller.majorController, theme, primaryColor),
            _buildEditField('department'.tr, controller.departmentController, theme, primaryColor),
            _buildEditField('phone_number'.tr, controller.phoneController, theme, primaryColor, keyboardType: TextInputType.phone),
            
            const SizedBox(height: 40),
            Obx(
              () => ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size.fromHeight(55),
                  elevation: 0,
                ),
                onPressed: controller.isSaving.value ? null : controller.updateProfile,
                child: controller.isSaving.value
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('save'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, ThemeData theme, Color primaryColor, {TextInputType keyboardType = TextInputType.text, bool readOnly = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.2))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryColor)),
          filled: true,
          fillColor: readOnly ? theme.dividerColor.withOpacity(0.05) : theme.cardColor,
        ),
      ),
    );
  }
}