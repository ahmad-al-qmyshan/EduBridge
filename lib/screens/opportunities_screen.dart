import 'package:flutter/material.dart';
import '../theme_manager.dart'; // تأكد من المسار الصحيح
import 'details_screen.dart';

class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. تعريف الألوان الديناميكية
    Color bgColor = ThemeManager.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
    Color textColor = ThemeManager.isDarkMode ? Colors.white : Colors.black87;
    Color cardColor = ThemeManager.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor, // استخدام لون الخلفية المتغير
      appBar: AppBar(
        title: Text("الفرص المتاحة", style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        centerTitle: true,
        backgroundColor: ThemeManager.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: TextField(
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: "بحث عن الفرص...",
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.search, color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // قائمة الفرص
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildOpportunityCard(context, "Software Engineering Intern", "Saudi Aramco", "Dhahran", "6,000 SAR", cardColor, textColor),
                _buildOpportunityCard(context, "Data Science Co-op Program", "NEOM", "Tabuk", "8,500 SAR", cardColor, textColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpportunityCard(BuildContext context, String title, String company, String location, String salary, Color cardCol, Color textCol) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailsScreen(title: title, company: company))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: cardCol, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textCol)),
            Text(company, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(salary, style: const TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold)),
                Text(location, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}