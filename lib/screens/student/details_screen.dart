import 'package:flutter/material.dart';

class DetailsScreen extends StatelessWidget {
  final String title;
  final String company;

  const DetailsScreen({super.key, required this.title, required this.company});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("تفاصيل الفرصة", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined))],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // هيدر الفرصة
            Container(
              padding: const EdgeInsets.all(25),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: const Color(0xFF00B894).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: const Icon(Icons.business, color: Color(0xFF00B894), size: 45),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        Text(company, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // تفاصيل الوظيفة سريعة
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildQuickInfo(Icons.location_on_outlined, "الرياض"),
                  _buildQuickInfo(Icons.timer_outlined, "3 أشهر"),
                  _buildQuickInfo(Icons.payments_outlined, "6,000 ريال"),
                ],
              ),
            ),
            
            const Divider(height: 50, indent: 25, endIndent: 25),

            // وصف الفرصة والمتطلبات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("وصف الفرصة", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text(
                    "نبحث عن متدرب شغوف للانضمام إلى فريق تطوير البرمجيات لدينا. ستعمل على مشاريع حقيقية باستخدام تقنيات حديثة وتكتسب خبرة عملية تحت إشراف مهندسين محترفين.",
                    style: TextStyle(color: Colors.grey, height: 1.6),
                  ),
                  const SizedBox(height: 25),
                  const Text("المتطلبات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  _buildRequirement("إلمام بلغة Dart وإطار العمل Flutter."),
                  _buildRequirement("معرفة بأساسيات قواعد البيانات SQL."),
                  _buildRequirement("مهارات تواصل ممتازة والقدرة على العمل الجماعي."),
                  
                  const SizedBox(height: 30),
                  const Text("طرق التواصل", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _buildContactInfo(Icons.email_outlined, "hr@company.com"),
                  _buildContactInfo(Icons.language_outlined, "www.company.com"),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // زر التقديم
            Padding(
              padding: const EdgeInsets.all(25),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00B894),
                  minimumSize: const Size.fromHeight(60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {},
                child: const Text("قدّم الآن", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF00B894), size: 20),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildRequirement(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF00B894), size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 15),
          Text(text, style: const TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}