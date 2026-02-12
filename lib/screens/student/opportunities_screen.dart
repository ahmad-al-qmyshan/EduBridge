import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الفرص التدريبية المتاحة"),
        backgroundColor: const Color(0xFF2D50ED), // لون مشروعك الأساسي
      ),
      body: StreamBuilder<QuerySnapshot>(
        // سنبحث في كولكشن اسمه opportunities
        stream: FirebaseFirestore.instance.collection('opportunities').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("لا توجد فرص متاحة حالياً"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.work, color: Color(0xFF2D50ED)),
                  title: Text(data['title'] ?? 'بدون عنوان', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${data['companyName']} - ${data['location']}"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // هنا سننتقل لصفحة التفاصيل لاحقاً
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}