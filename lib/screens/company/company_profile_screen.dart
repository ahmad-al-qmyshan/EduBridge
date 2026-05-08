import 'package:edubridge/screens/company/company_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/settings_controller.dart';
import '../../models/company_model.dart';
import 'edit_company_profile_screen.dart';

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
              Get.to(() => const EditCompanyProfileScreen());
            },
          ),
        ],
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
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(theme, company),
              const SizedBox(height: 24),
              _buildQuickLinks(theme, company),
              const SizedBox(height: 32),
              
              _buildSectionTitle(theme, 'about'.tr),
              const SizedBox(height: 12),
              Builder(
                builder: (context) {
                  final bool hasDescription = (company.description ?? '').trim().isNotEmpty;
                  return Text(
                    hasDescription ? company.description! : 'no_description_provided'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: hasDescription ? theme.textTheme.bodyMedium?.color : Colors.grey,
                      height: 1.5,
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              _buildAboutSection(theme, company),
              const SizedBox(height: 32),
              
              OutlinedButton.icon(
                onPressed: controller.logout,
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: Text("logout".tr, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  minimumSize: const Size.fromHeight(55),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(ThemeData theme, CompanyModel company) {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: const Color(0xFF2196F3).withOpacity(0.1),
          child: const Icon(Icons.business, size: 48, color: const Color(0xFF2196F3)),
        ),
        const SizedBox(height: 16),
        Text(
          company.name.isNotEmpty ? company.name : 'unknown_company'.tr,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          company.sector.isNotEmpty ? company.sector : 'sector_not_specified'.tr,
          style: theme.textTheme.titleMedium?.copyWith(
            color: const Color(0xFF2196F3),
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQuickLinks(ThemeData theme, CompanyModel company) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              final String url = company.websiteUrl?.trim() ?? '';
              if (url.isNotEmpty) {
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  Get.snackbar('Error', 'Cannot open website.');
                }
              } else {
                Get.snackbar('Notice', 'Website is not available.', snackPosition: SnackPosition.BOTTOM);
              }
            },
            icon: const Icon(Icons.language_outlined, size: 20),
            label: const Text("Website"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              if (company.googleMapsUrl.isNotEmpty) {
                final uri = Uri.parse(company.googleMapsUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  Get.snackbar('Notice', 'Cannot open maps.');
                }
              } else {
                Get.snackbar('Notice', 'No Google Maps link provided.');
              }
            },
            icon: const Icon(Icons.map_outlined, size: 20),
            label: const Text("Google Maps"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildAboutSection(ThemeData theme, CompanyModel company) {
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
          _buildInfoTile(theme, Icons.email_outlined, 'email'.tr, company.email, textDirection: TextDirection.ltr),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
          _buildInfoTile(theme, Icons.location_city_outlined, 'city'.tr, company.city),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
          _buildInfoTile(theme, Icons.assignment_outlined, 'registration_number'.tr, company.registrationNumber, textDirection: TextDirection.ltr),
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
}