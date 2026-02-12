import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // جلب الـ UID الخاص بالمستخدم المسجل حالياً
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("الملف الشخصي")),
      body: StreamBuilder<DocumentSnapshot>(
        // تحديد مكان البيانات في Firestore باستخدام الـ UID
        stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, snapshot) {
          // حالة الانتظار (تحميل البيانات)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // في حال عدم وجود بيانات
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("لا توجد بيانات متاحة"));
          }

          // استخراج البيانات من الـ Snapshot
          var userData = snapshot.data!.data() as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
                const SizedBox(height: 20),
                // عرض الاسم الأول الذي سجلناه في صفحة SignupStudentScreen
                _buildInfoTile("الاسم الأول", userData['firstName'] ?? 'غير متوفر'),
                _buildInfoTile("اسم العائلة", userData['lastName'] ?? 'غير متوفر'),
                _buildInfoTile("البريد الإلكتروني", userData['email'] ?? 'غير متوفر'),
                _buildInfoTile("نوع الحساب", userData['role'] ?? 'غير متوفر'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
      trailing: const Icon(Icons.edit_note),
    );
  }
}