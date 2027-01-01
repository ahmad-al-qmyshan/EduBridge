import 'package:edubridge/screens/company/instructor_main_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'instructor_home_screen.dart';

class InstructorMainWrapper extends StatelessWidget {
  const InstructorMainWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorMainController());
    final theme = Theme.of(context);

    // List of screens for the BottomNavigationBar
    final List<Widget> pages = [
      const InstructorHomeScreen(),
      const Center(child: Text("Messages Placeholder")),
      const Center(child: Text("Profile Placeholder")),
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
              BottomNavigationBarItem(icon: const Icon(Icons.people_outline), activeIcon: const Icon(Icons.people), label: 'my_students'.tr == 'my_students' ? 'My Students' : 'my_students'.tr),
              BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline), activeIcon: const Icon(Icons.chat_bubble), label: 'messages'.tr == 'messages' ? 'Messages' : 'messages'.tr),
              BottomNavigationBarItem(icon: const Icon(Icons.person_outline), activeIcon: const Icon(Icons.person), label: 'profile'.tr == 'profile' ? 'Profile' : 'profile'.tr),
            ],
          ),
        ),
      ),
    );
  }
}