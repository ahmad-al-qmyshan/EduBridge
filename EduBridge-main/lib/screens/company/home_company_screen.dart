import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeCompanyScreen extends StatelessWidget {
  const HomeCompanyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2D50ED);
    const Color darkNavy = Color(0xFF06112D);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("لوحة تحكم الشركة", 
          style: TextStyle(color: darkNavy, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red), 
            onPressed: () => FirebaseAuth.instance.signOut()
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("أهلاً بك،", style: TextStyle(fontSize: 18, color: Colors.grey)),
            const Text("إدارة الفرص التدريبية", 
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: darkNavy)),
            const SizedBox(height: 25),
            
            // زر إضافة فرصة جديدة
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/add_opportunity'),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: primaryBlue, borderRadius: BorderRadius.circular(20)),
                child: const Row(
                  children: [
                    Icon(Icons.add_circle_outline, color: Colors.white, size: 30),
                    SizedBox(width: 15),
                    Text("نشر فرصة تدريبية جديدة", 
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text("الفرص المنشورة حالياً", 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('opportunities')
                    .where('companyId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("لا توجد فرص منشورة بعد"));
                  }
                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var data = snapshot.data!.docs[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("الموقع: ${data['location']}"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}