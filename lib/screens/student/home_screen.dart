import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:edubridge/screens/student/main_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:edubridge/models/opportunity_model.dart';
import 'package:edubridge/models/student_model.dart';
import 'package:edubridge/controllers/settings_controller.dart';
import 'package:edubridge/controllers/applications_controller.dart';

// تأكد من صحة مسارات هذه الاستدعاءات بناءً على هيكلة مجلداتك
import 'package:edubridge/screens/student/applications_screen.dart';
import 'package:edubridge/screens/student/opportunity_details_screen.dart';
import 'package:edubridge/screens/notifications_screen.dart';
import 'package:edubridge/screens/student/ai_mentor_screen.dart';

// =============================================================================
// GetX Controller for Student Home
// =============================================================================
class StudentHomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Data holders
  final student = Rxn<StudentModel>();
  final opportunities = <OpportunityModel>[].obs;

  // UI State
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllData();
  }

  Future<void> fetchAllData() async {
    isLoading.value = true;
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      // Optionally, sign out user if UID is missing
      return;
    }

    // Fetch all data concurrently for a faster load time
    await Future.wait([
      _fetchStudentData(uid),
    ]);

    // Keep opportunities as a stream for real-time updates
    _streamRecentOpportunities();

    isLoading.value = false;
  }

  Future<void> _fetchStudentData(String uid) async {
    try {
      var doc = await _firestore.collection('Students').doc(uid).get();
      if (!doc.exists) {
        doc = await _firestore.collection('StudentModel').doc(uid).get();
      }
      if (!doc.exists) {
        doc = await _firestore.collection('students').doc(uid).get();
      }

      if (doc.exists) {
        student.value = StudentModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      // Handle error silently or with a non-blocking notification
      debugPrint("Error fetching student data: $e");
    }
  }

  void _streamRecentOpportunities() {
    _firestore
        .collection('Opportunities')
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(5)
        .snapshots()
        .listen(
      (snapshot) {
        opportunities.value = snapshot.docs
            .map((doc) => OpportunityModel.fromMap(doc.data(), doc.id))
            .toList();
      },
      onError: (e) {
        Get.snackbar("Error".tr, "Failed to load opportunities: $e");
      },
    );
  }

  void logout() async {
    await _auth.signOut();
    Get.offAllNamed('/welcome');
  }
}

// =============================================================================
// Student Home View
// =============================================================================
class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StudentHomeController());
    final settingsController = Get.find<SettingsController>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  _buildHeader(theme, controller, settingsController),
                  const SizedBox(height: 24),
                  
                  _buildStatusCards(theme, controller),
                  const SizedBox(height: 32),
                  _buildFeaturedOpportunities(theme, controller),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, StudentHomeController controller, SettingsController settingsController) {
    final studentName = controller.student.value?.firstName ?? 'Student';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'welcome_back'.tr,
                style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey),
              ),
              Text(
                studentName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.smart_toy_outlined),
              tooltip: 'AI Mentor',
              onPressed: () => Get.to(() => const AIMentorScreen()),
            ),
            const NotificationBell(), // أيقونة الإشعارات
            IconButton(
              icon: const Icon(Icons.language_outlined),
              onPressed: settingsController.toggleLocale,
            ),
            Obx(() => IconButton(
                  icon: Icon(
                    // Use the reactive variable from the controller
                    settingsController.isDarkMode.value
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  ),
                  onPressed: settingsController.toggleTheme,
                )),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusCards(ThemeData theme, StudentHomeController controller) {
    final appsController = Get.put(ApplicationsController()); // Inject the controller managing your lists
    
    return Row(
      children: [
        // 1. In Review Card (Orange)
        Expanded(
          child: Obx(() => _buildStatusCard(
            theme, 
            icon: Icons.hourglass_top_outlined, 
            count: appsController.inReviewCount.toString(), 
            label: 'in_review'.tr, 
            color: Colors.orange,
            onTap: () {
              final appsController = Get.put(ApplicationsController());
              appsController.changeFilter('In Review');
              if (Get.isRegistered<MainWrapperController>()) {
                Get.find<MainWrapperController>().changePage(2);
              }
            },
          )),
        ),
        const SizedBox(width: 16),
        // 2. Accepted Card (Green)
        Expanded(
          child: Obx(() => _buildStatusCard(
            theme, 
            icon: Icons.check_circle_outline, 
            count: appsController.acceptedCount.toString(), 
            label: 'accepted'.tr, 
            color: Colors.green,
            onTap: () {
              final appsController = Get.put(ApplicationsController());
              appsController.changeFilter('Accepted');
              if (Get.isRegistered<MainWrapperController>()) {
                Get.find<MainWrapperController>().changePage(2);
              }
            },
          )),
        ),
        const SizedBox(width: 16),
        // 3. Rejected Card (Red)
        Expanded(
          child: Obx(() => _buildStatusCard(
            theme, 
            icon: Icons.cancel_outlined, 
            count: appsController.rejectedCount.toString(), 
            label: 'rejected'.tr, 
            color: Colors.red,
            onTap: () {
              final appsController = Get.put(ApplicationsController());
              appsController.changeFilter('Rejected');
              if (Get.isRegistered<MainWrapperController>()) {
                Get.find<MainWrapperController>().changePage(2);
              }
            },
          )),
        ),
      ],
    );
  }

  Widget _buildStatusCard(ThemeData theme, {required IconData icon, required String count, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1), 
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2), width: 1), // لمسة جمالية خفيفة للحدود
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(count, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
            Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedOpportunities(ThemeData theme, StudentHomeController controller) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('latest_opportunities'.tr, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => Get.find<MainWrapperController>().changePage(1), 
              child: Text('see_all'.tr, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))
            ),
          ],
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.opportunities.isEmpty) {
            return Center(child: Text('no_opportunities'.tr));
          }
            final displayList = controller.opportunities.take(3).toList();
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
              itemCount: displayList.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) => _buildOpportunityCard(theme, displayList[index]),
          );
        }),
      ],
    );
  }

  Widget _buildOpportunityCard(ThemeData theme, OpportunityModel opp) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor, 
        borderRadius: BorderRadius.circular(16), 
        border: Border.all(color: theme.dividerColor.withOpacity(0.1))
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const CircleAvatar(radius: 24, backgroundColor: Color(0xFFF5F5F5), child: Icon(Icons.business, color: Colors.grey)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(opp.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              Text(opp.companyName, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)), 
            ])),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Icon(Icons.location_on_outlined, color: Colors.grey, size: 16),
            const SizedBox(width: 4),
            Text(opp.location, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
            const SizedBox(width: 16),
            Icon(Icons.timer_outlined, color: Colors.grey, size: 16),
            const SizedBox(width: 4),
            Text('${opp.duration} ${int.tryParse(opp.duration.toString()) == 1 ? 'month_single'.tr : 'months'.tr}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            _buildChip(theme, opp.type == 'Summer Internship' ? 'summer_internship'.tr : (opp.type == 'Cooperative Training' ? 'cooperative_training'.tr : opp.type.tr), theme.colorScheme.primary),
            if (opp.salary != 'Not specified') ...[
              const SizedBox(width: 8),
              _buildChip(theme, opp.salary, Colors.green),
            ]
          ]),
          const Divider(height: 32),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            // تم تفعيل زر التفاصيل هنا لينقل المستخدم إلى الشاشة المطلوبة
            TextButton(
              onPressed: () => Get.to(() => OpportunityDetailsScreen(opportunity: opp)), 
              child: Row(children: [
                Text('view_details'.tr, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward, color: theme.colorScheme.primary, size: 16),
              ])
            )
          ])
        ],
      ),
    );
  }

  Widget _buildChip(ThemeData theme, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
    );
  }
}