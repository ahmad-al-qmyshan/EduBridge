import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/opportunity_model.dart';
import '../../services/database_service.dart';
import 'package:get/get.dart';

class AddOpportunityScreen extends StatefulWidget {
  const AddOpportunityScreen({super.key});

  @override
  State<AddOpportunityScreen> createState() => _AddOpportunityScreenState();
}

class _AddOpportunityScreenState extends State<AddOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController(); // For City
  final _salaryController = TextEditingController();
  final _durationController = TextEditingController();
  final _descController = TextEditingController();
  final _requirementsController = TextEditingController();

  String? _selectedRegion;
  String? _selectedMajor;
  String? _selectedType;

  bool _isLoading = false;

  // Data for dropdowns
  final List<String> _regions = ['Riyadh', 'Makkah', 'Eastern', 'Asir', 'Madinah', 'Tabuk', 'Qassim', 'Hail', 'Jazan', 'Najran', 'Al Baha', 'Northern Borders', 'Al Jouf'];
  final List<String> _fields = ['Computer Science & IT', 'Business & Administration', 'Engineering & Architecture', 'Health Sciences', 'Humanities & Arts', 'Sciences'];
  final List<String> _types = ['Summer Internship', 'Cooperative Training'];

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _durationController.dispose();
    _descController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _submitOpportunity() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("الرجاء تعبئة جميع الحقول المطلوبة")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }
      
      // Using a dummy company name for now. This should be fetched from the company's profile.
      const String companyName = "EduBridge Partner Company";

      final newOpportunity = OpportunityModel(
        id: '', // Firestore will generate this.
        title: _titleController.text.trim(),
        companyName: companyName,
        location: _locationController.text.trim(),
        region: 'Riyadh',
        type: 'Summer Internship',
        duration: '3 months',
        salary: '5000 SAR',
        major: 'Computer Science & IT',
        description: _descController.text.trim(),
        requirements: '',
        createdAt: DateTime.now(),
      );

      await DatabaseService().addOpportunity(newOpportunity);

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