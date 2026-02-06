import 'package:flutter/material.dart';
import '../theme_manager.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // تحديد الألوان بناءً على حالة الثيم
    Color bgColor = ThemeManager.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
    Color textColor = ThemeManager.isDarkMode ? Colors.white : Colors.black87;
    Color cardColor = ThemeManager.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Applications", style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 1. أزرار الفلترة العلوية (نفس الصورة بالضبط)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFilterTab("All", "0", true, cardColor),
                _buildFilterTab("Submitted", "0", false, cardColor),
                _buildFilterTab("Review", "0", false, cardColor),
              ],
            ),
          ),
          
          const Spacer(flex: 2),

          // 2. أيقونة الحالة الفارغة (في المنتصف)
          Icon(
            Icons.assignment_outlined, 
            size: 100, 
            color: ThemeManager.isDarkMode ? Colors.grey[800] : Colors.grey[300]
          ),
          const SizedBox(height: 25),
          
          Text(
            "No applications yet", 
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)
          ),
          const SizedBox(height: 10),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: Text(
              "Start applying to opportunities to see them here",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], fontSize: 15, height: 1.5),
            ),
          ),
          
          const Spacer(flex: 3),
        ],
      ),
    );
  }

  // ودجت بناء أزرار الفلترة
  Widget _buildFilterTab(String label, String count, bool isActive, Color cardCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF00B894).withOpacity(0.1) : cardCol,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isActive ? const Color(0xFF00B894) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Text(
            label, 
            style: TextStyle(
              color: isActive ? const Color(0xFF00B894) : Colors.grey, 
              fontWeight: FontWeight.bold
            )
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 10,
            backgroundColor: isActive ? const Color(0xFF00B894) : Colors.grey[400],
            child: Text(
              count, 
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
            ),
          ),
        ],
      ),
    );
  }
}