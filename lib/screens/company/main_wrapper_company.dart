import 'package:edubridge/models/main_wrapper_company_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'company_home_screen.dart';
import 'manage_opportunities_screen.dart';
import 'company_applications_screen.dart';
import 'company_profile_screen.dart';

// =============================================================================
// Main Wrapper View for Company
// =============================================================================
class MainWrapperCompany extends StatelessWidget {
  const MainWrapperCompany({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MainWrapperCompanyController());
    final theme = Theme.of(context);

    // List of screens for the BottomNavigationBar
    final List<Widget> pages = [
      const CompanyHomeScreen(),
      const ManageOpportunitiesScreen(),
      const CompanyApplicationsScreen(),
      const CompanyProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Obx(() => IndexedStack(
            index: controller.currentIndex.value,
            children: pages,
          )),
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: theme.dividerColor.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changePage,
            backgroundColor: theme.scaffoldBackgroundColor,
            selectedItemColor: const Color(0xFF6D28D9), // EduBridge Purple
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home),
                label: 'home'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.work_outline),
                activeIcon: const Icon(Icons.work),
                label: 'opportunities'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.description_outlined),
                activeIcon: const Icon(Icons.description),
                label: 'applications'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                activeIcon: const Icon(Icons.person),
                label: 'profile'.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}