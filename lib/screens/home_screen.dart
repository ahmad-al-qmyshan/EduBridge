import 'package:flutter/material.dart';
import '../theme_manager.dart';
import 'profile_screen.dart' hide ThemeManager;
import 'opportunities_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Color textColor = ThemeManager.isDarkMode ? Colors.white : Colors.black87;
    Color cardColor = ThemeManager.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: Colors.transparent, // تعتمد على خلفية المحرك
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("أهلاً بك مجدداً،", style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Text("أحمد عبود", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
                    child: const CircleAvatar(radius: 25, backgroundColor: Color(0xFF00B894), child: Icon(Icons.person, color: Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              // الإحصائيات
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard("المقدمة", "5", Icons.business_center_outlined, Colors.blue, cardColor, textColor),
                  _buildStatCard("قيد المراجعة", "2", Icons.history_toggle_off, Colors.orange, cardColor, textColor),
                  _buildStatCard("المقبولة", "1", Icons.check_circle_outline, const Color(0xFF00B894), cardColor, textColor),
                ],
              ),
              const SizedBox(height: 35),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("فرص مميزة لك", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const OpportunitiesScreen())),
                    child: const Text("See All", style: TextStyle(color: Color(0xFF00B894))),
                  ),
                ],
              ),
              _buildJobCard("Software Engineering Intern", "Saudi Aramco", "6,000 SAR", cardColor, textColor),
              _buildJobCard("Data Science Co-op Program", "NEOM", "8,500 SAR", cardColor, textColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color, Color cardColor, Color textColor) {
    return Container(
      width: 100, padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [Icon(icon, color: color, size: 30), const SizedBox(height: 10), Text(count, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)), Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11), textAlign: TextAlign.center)]),
    );
  }

  Widget _buildJobCard(String title, String company, String salary, Color cardColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(top: 15), padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Icon(Icons.business, color: Color(0xFF00B894), size: 30),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)), Text(company, style: const TextStyle(color: Colors.grey))])),
          Text(salary, style: const TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}