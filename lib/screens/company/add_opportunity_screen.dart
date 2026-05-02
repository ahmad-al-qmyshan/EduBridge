import 'package:edubridge/models/add_opportunity_controller.dart';

import 'package:flutter/material.dart';
// Required for GetX .tr string translations
import 'package:get/get.dart';

class AddOpportunityScreen extends StatelessWidget {
  const AddOpportunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AddOpportunityController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Post New Opportunity'), // Fallback string to unblock build
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle(theme, 'Opportunity Details'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: controller.titleController,
                  label: 'Title',
                  theme: theme,
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required field' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField(
                      controller: controller.locationController,
                      label: 'city'.tr,
                      theme: theme,
                      validator: (val) => val == null || val.trim().isEmpty ? 'required_field'.tr : null,
                    )),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDropdown(
                      value: controller.selectedRegion.value,
                      items: controller.saudiRegions,
                      label: 'Region',
                      theme: theme,
                      onChanged: (val) => controller.selectedRegion.value = val,
                    )),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildDropdown(
                      value: controller.selectedMajor.value,
                      items: controller.majors,
                      label: 'Major',
                      theme: theme,
                      onChanged: (val) => controller.selectedMajor.value = val,
                    )),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDropdown(
                      value: controller.selectedType.value,
                      items: controller.types,
                      label: 'Type',
                      theme: theme,
                      onChanged: (val) => controller.selectedType.value = val,
                    )),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField(
                      controller: controller.durationController,
                      label: 'Duration', // e.g., "3 Months"
                      theme: theme,
                      validator: (val) => val == null || val.trim().isEmpty ? 'Required field' : null,
                    )),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField(
                      controller: controller.salaryController,
                      label: 'Salary',
                      theme: theme,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Required field';
                        if (double.tryParse(val) == null) return 'Numbers only';
                        return null;
                      },
                    )),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSectionTitle(theme, 'Description'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: controller.descriptionController,
                  label: 'Description',
                  theme: theme,
                  maxLines: 4,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Required field';
                    if (val.trim().length < 20) return 'Minimum 20 characters required';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                _buildSectionTitle(theme, 'Requirements'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: controller.requirementsController,
                  label: 'Requirements',
                  theme: theme,
                  maxLines: 4,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Required field';
                    if (val.trim().length < 20) return 'Minimum 20 characters required';
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: controller.isSaving.value ? null : controller.saveOpportunity,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                  child: controller.isSaving.value
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Publish Opportunity', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required ThemeData theme,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        filled: true,
        fillColor: theme.cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2196F3)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String label,
    required ThemeData theme,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis))).toList(),
      onChanged: onChanged,
      validator: (val) => val == null ? 'Required field' : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: theme.cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2196F3)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}