import 'package:edubridge/screens/company/company_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/settings_controller.dart';
import '../../models/company_model.dart';

class CompanyProfileScreen extends StatelessWidget {
  const CompanyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CompanyProfileController());
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('profile'.tr),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
        }

        final company = controller.company.value;
        if (company == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.business_outlined, size: 80, color: theme.dividerColor),
                const SizedBox(height: 16),
                Text(
                  'profile_data_unavailable'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPremiumHeader(theme, company),
              const SizedBox(height: 24),
              
              _buildSectionTitle(theme, 'company_details'.tr),
              const SizedBox(height: 12),
              _buildInfoSection(theme, company),
              const SizedBox(height: 24),
              
              _buildSectionTitle(theme, 'app_settings'.tr),
              const SizedBox(height: 12),
              _buildSettingsSection(theme, settingsController),
              const SizedBox(height: 32),
              
              _buildActionButtons(controller),
              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPremiumHeader(ThemeData theme, CompanyModel company) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2196F3).withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2196F3).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF2196F3).withOpacity(0.3), width: 3),
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: theme.scaffoldBackgroundColor,
              child: const Icon(Icons.business_outlined, size: 50, color: Color(0xFF2196F3)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            company.name.isNotEmpty ? company.name : 'unknown_company'.tr,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            company.sector.isNotEmpty ? company.sector : 'sector_not_specified'.tr,
            style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF2196F3)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInfoSection(ThemeData theme, CompanyModel company) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoTile(theme, Icons.email_outlined, 'email'.tr, company.email, textDirection: TextDirection.ltr),
          const Divider(height: 1),
          _buildInfoTile(theme, Icons.domain_outlined, 'sector'.tr, company.sector),
          const Divider(height: 1),
          _buildInfoTile(theme, Icons.location_city_outlined, 'city'.tr, company.city),
          const Divider(height: 1),
          _buildInfoTile(theme, Icons.assignment_outlined, 'registration_number'.tr, company.registrationNumber, textDirection: TextDirection.ltr),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(ThemeData theme, SettingsController settingsController) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined, color: Color(0xFF2196F3)),
            title: Text('theme'.tr, style: theme.textTheme.titleMedium),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: settingsController.toggleTheme,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.language_outlined, color: Color(0xFF2196F3)),
            title: Text('language'.tr, style: theme.textTheme.titleMedium),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: settingsController.toggleLocale,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(ThemeData theme, IconData icon, String title, String value, {TextDirection? textDirection}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF2196F3).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF2196F3), size: 20),
      ),
      title: Text(title, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
      subtitle: Text(
        value.isNotEmpty ? value : 'not_provided'.tr,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        textDirection: textDirection,
      ),
    );
  }

  Widget _buildActionButtons(CompanyProfileController controller) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () {
            Get.snackbar('Info', 'Edit Profile functionality coming soon!', backgroundColor: const Color(0xFF2196F3), colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
          },
          icon: const Icon(Icons.edit_outlined),
          label: Text(
            'edit_profile'.tr,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            minimumSize: const Size.fromHeight(55),
            elevation: 0,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: controller.logout,
          icon: const Icon(Icons.logout),
          label: Text(
            'logout'.tr,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            minimumSize: const Size.fromHeight(55),
            elevation: 0,
          ),
        ),
      ],
    );
  }
}