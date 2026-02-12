import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddOpportunityScreen extends StatefulWidget {
  const AddOpportunityScreen({super.key});

  @override
  State<AddOpportunityScreen> createState() => _AddOpportunityScreenState();
}

class _AddOpportunityScreenState extends State<AddOpportunityScreen> {
  // معرفات الحقول للتحكم في النصوص
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isLoading = false;

  // دالة رفع البيانات إلى Firestore
  Future<void> _submitOpportunity() async {
    if (_titleController.text.isEmpty || _descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("الرجاء تعبئة البيانات الأساسية")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      
      // إضافة مستند جديد في كولكشن opportunities
      await FirebaseFirestore.instance.collection('opportunities').add({
        'title': _titleController.text,
        'description': _descController.text,
        'location': _locationController.text,
        'companyId': user?.uid, // ربط الفرصة بالشركة اللي أضافتها
        'createdAt': FieldValue.serverTimestamp(), // توقت الإضافة تلقائياً
      });

      if (mounted) {
        Navigator.pop(context); // العودة للخلف بعد النجاح
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("تم إضافة الفرصة بنجاح!")),
        );
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إضافة فرصة تدريبية")),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(controller: _titleController, decoration: const InputDecoration(labelText: "عنوان الفرصة")),
                  const SizedBox(height: 15),
                  TextField(controller: _locationController, decoration: const InputDecoration(labelText: "الموقع (المدينة)")),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _descController, 
                    maxLines: 4, 
                    decoration: const InputDecoration(labelText: "وصف الفرصة ومتطلباتها", alignLabelWithHint: true, border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _submitOpportunity,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: const Text("نشر الفرصة الآن"),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}