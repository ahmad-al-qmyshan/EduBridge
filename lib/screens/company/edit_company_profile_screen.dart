import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'edit_company_profile_controller.dart';

class EditCompanyProfileScreen extends StatelessWidget {
  const EditCompanyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditCompanyProfileController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('edit_profile'.tr),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "company_details".tr,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildEditField('company_name'.tr, controller.nameController, theme),
            _buildEditField('city'.tr, controller.cityController, theme),
            _buildEditField('sector'.tr, controller.sectorController, theme),
            _buildEditField('Google Maps URL', controller.googleMapsUrlController, theme, keyboardType: TextInputType.url),
            _buildEditField('website'.tr, controller.websiteUrlController, theme, keyboardType: TextInputType.url),
            _buildEditField('about_company'.tr, controller.descriptionController, theme, maxLines: 4),
            
            const SizedBox(height: 40),
            Obx(
              () => ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  minimumSize: const Size.fromHeight(55),
                  elevation: 0,
                ),
                onPressed: controller.isSaving.value ? null : controller.updateProfile,
                child: controller.isSaving.value
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text('save'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, ThemeData theme, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: maxLines > 1, // للمحاذاة الصحيحة في الحقول متعددة الأسطر
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2196F3)),
          ),
          filled: true,
          fillColor: theme.cardColor,
        ),
      ),
    );
  }
}