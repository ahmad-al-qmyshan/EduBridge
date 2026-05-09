import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/screens/student/home_screen.dart';
import 'package:edubridge/screens/student/opportunities_screen.dart';
import 'package:edubridge/screens/student/applications_screen.dart';
import 'package:edubridge/screens/student/profile_screen.dart';
import 'package:edubridge/screens/student/chat_screen.dart';

// =============================================================================
// GetX Controller for Navigation
// =============================================================================
class MainWrapperController extends GetxController {
  final currentIndex = 0.obs;

  void changePage(int index) {
    currentIndex.value = index;
  }
}

// =============================================================================
// Main Wrapper View
// =============================================================================
class MainWrapper extends StatelessWidget {
  const MainWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MainWrapperController());
    final theme = Theme.of(context);

    // List of screens for the BottomNavigationBar
    final List<Widget> pages = [
      const StudentHomeScreen(),
      const OpportunitiesScreen(),
      const ApplicationsScreen(),
      const ChatScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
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
            selectedItemColor: theme.colorScheme.primary,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            elevation: 0, // Minimalist, no heavy shadows
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'home'.tr,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.work_outline),
                activeIcon: Icon(Icons.work),
                label: 'opportunities'.tr,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_outlined),
                activeIcon: Icon(Icons.assignment),
                label: 'applications'.tr,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline),
                activeIcon: Icon(Icons.chat_bubble),
                label: 'communication'.tr,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'profile'.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}