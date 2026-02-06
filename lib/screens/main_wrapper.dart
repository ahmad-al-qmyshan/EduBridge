import 'package:flutter/material.dart';
import '../theme_manager.dart';
import 'home_screen.dart';
import 'opportunities_screen.dart';
import 'applications_screen.dart';
import 'profile_screen.dart' hide ThemeManager;

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    const OpportunitiesScreen(),
    const ApplicationsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // تحديد الألوان بناءً على حالة الثيم
    Color bgColor = ThemeManager.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
    Color navBarColor = ThemeManager.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: navBarColor,
        selectedItemColor: const Color(0xFF00B894),
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'الفرص'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), label: 'طلباتي'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }
}