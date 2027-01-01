import 'package:edubridge/instructor_students_screen.dart';
import 'package:edubridge/instructor_wrapper_controller.dart';
import 'package:edubridge/screens/instructor/instructor_home_screen.dart';
import 'package:edubridge/screens/instructor/instructor_profile_screen.dart';
import 'package:edubridge/screens/instructor/instructor_messages_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InstructorMainWrapper extends StatelessWidget {
  const InstructorMainWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InstructorWrapperController());
    final theme = Theme.of(context);

    // List of screens for the BottomNavigationBar
    final List<Widget> pages = [
      const InstructorHomeScreen(),
      const InstructorStudentsScreen(),
      const InstructorMessagesScreen(),
      const InstructorProfileScreen(),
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
                icon: const Icon(Icons.people_outline),
                activeIcon: const Icon(Icons.people),
                label: 'my_students'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.chat_bubble_outline),
                activeIcon: const Icon(Icons.chat_bubble),
                label: 'messages'.tr,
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