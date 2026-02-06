import 'package:flutter/material.dart';
import '../theme_manager.dart'; // ملف إدارة الثيم

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    // تحديد الألوان بناءً على حالة الثيم العالمي
    Color bgColor = ThemeManager.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
    Color cardColor = ThemeManager.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = ThemeManager.isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Profile", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent, elevation: 0, centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView( // يسمح لك بالنزول تحت لرؤية باقي المعلومات
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. الصورة الشخصية والاسم
            const CircleAvatar(radius: 60, backgroundColor: Color(0xFF00B894), child: Icon(Icons.person, size: 70, color: Colors.white)),
            const SizedBox(height: 15),
            Text("أحمد ال قميشان", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
            const Text("Information System", style: TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold)),
            const Text("King Khaled University", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0077B5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              onPressed: () {}, icon: const Icon(Icons.link, color: Colors.white), label: const Text("LinkedIn Profile", style: TextStyle(color: Colors.white)),
            ),
            
            const SizedBox(height: 25),
            // 2. إحصائيات سريعة (GPA, Graduation)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatBox("4.5", "GPA", cardColor),
                _buildStatBox("2026", "Graduation", cardColor),
                _buildStatBox("8", "Skills", cardColor),
              ],
            ),

            const SizedBox(height: 30),
            // 3. تفعيل الدارك مود (يؤثر على كل الشاشات)
            _buildSectionHeader("Settings", textColor),
            Card(
              color: cardColor, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: SwitchListTile(
                secondary: Icon(Icons.dark_mode, color: ThemeManager.isDarkMode ? Colors.amber : Colors.grey),
                title: Text("Dark Mode", style: TextStyle(color: textColor)),
                value: ThemeManager.isDarkMode,
                activeColor: const Color(0xFF00B894),
                onChanged: (value) {
                  setState(() { ThemeManager.isDarkMode = value; }); // تحديث الحالة
                },
              ),
            ),

            const SizedBox(height: 30),
            // 4. قسم النبذة (About)
            _buildSectionHeader("About", textColor),
            Text(
              "Passionate computer science student with strong interest in AI and software development. Seeking opportunities to apply my skills in real-world projects.",
              style: TextStyle(color: Colors.grey[600], height: 1.5),
            ),

            const SizedBox(height: 30),
            // 5. معلومات التواصل (Contact)
            _buildSectionHeader("Contact Information", textColor),
            _buildInfoCard(Icons.email_outlined, "Email", "ahmadalqmyshan@gmail.com", cardColor, textColor),
            _buildInfoCard(Icons.phone_android_outlined, "Phone", "+966 556928887", cardColor, textColor),

            const SizedBox(height: 30),
            // 6. شريط اكتمال الملف (Progress)
            _buildSectionHeader("Profile Progress", textColor),
            _buildProgressCard(cardColor, textColor),

            const SizedBox(height: 30),
            // 7. المهارات (Skills)
            _buildSectionHeader("Skills", textColor),
            Wrap(
              spacing: 10, runSpacing: 10,
              children: ["Python", "JavaScript", "React", "SQL", "Data Analysis", "Team Leadership"].map((s) => _buildSkillTag(s)).toList(),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // دوال بناء الأجزاء الصغيرة
  Widget _buildStatBox(String val, String label, Color color) {
    return Container(
      width: 100, padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00B894))), Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey))]),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(padding: const EdgeInsets.only(bottom: 15), child: Align(alignment: Alignment.centerLeft, child: Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color))));
  }

  Widget _buildInfoCard(IconData icon, String title, String val, Color cardCol, Color textCol) {
    return Card(
      color: cardCol, elevation: 0, margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(leading: Icon(icon, color: const Color(0xFF00B894)), title: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)), subtitle: Text(val, style: TextStyle(fontWeight: FontWeight.bold, color: textCol))),
    );
  }

  Widget _buildProgressCard(Color cardCol, Color textCol) {
    return Container(
      padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: cardCol, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Completeness", style: TextStyle(color: textCol)), const Text("90%", style: TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold))]),
        const SizedBox(height: 15),
        const LinearProgressIndicator(value: 0.9, backgroundColor: Color(0xFFE0E0E0), color: Color(0xFF00B894), minHeight: 8),
      ]),
    );
  }

  Widget _buildSkillTag(String skill) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8), decoration: BoxDecoration(color: const Color(0xFF00B894).withOpacity(0.1), borderRadius: BorderRadius.circular(20)), child: Text(skill, style: const TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold)));
  }
}