import 'package:edubridge/company_applications_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/application_model.dart';
import 'applicant_card.dart';

class CompanyApplicationsScreen extends StatelessWidget {
  const CompanyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CompanyApplicationsController());
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Applications'),
          centerTitle: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          bottom: TabBar(
            indicatorColor: const Color(0xFF2196F3),
            labelColor: const Color(0xFF2196F3),
            unselectedLabelColor: Colors.grey,
            indicatorWeight: 3,
            tabs: const [
              Tab(text: 'Pending'),
              Tab(text: 'Accepted'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTabContent(theme, controller, isPending: true),
            _buildTabContent(theme, controller, isAccepted: true),
            _buildTabContent(theme, controller, isRejected: true),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(ThemeData theme, CompanyApplicationsController controller, {bool isPending = false, bool isAccepted = false, bool isRejected = false}) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
      }

      List<ApplicationModel> listToDisplay = [];
      if (isPending) listToDisplay = controller.pendingApplications;
      if (isAccepted) listToDisplay = controller.acceptedApplications;
      if (isRejected) listToDisplay = controller.rejectedApplications;

      if (listToDisplay.isEmpty) {
        return _buildEmptyState(theme, isPending ? 'No pending applications.' : (isAccepted ? 'No accepted students yet.' : 'No rejected applications.'));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(20.0),
        itemCount: listToDisplay.length,
        itemBuilder: (context, index) {
          final app = listToDisplay[index];
          
          return Obx(() {
            final studentData = controller.studentDetails[app.studentId];
            final String? major = studentData?['major']?.toString();
            final double? gpa = (studentData?['gpa'] as num?)?.toDouble();

            return ApplicantCard(
              application: app,
              controller: controller,
              major: major,
              gpa: gpa,
              isPendingTab: isPending,
            );
          });
        },
      );
    });
  }

  Widget _buildEmptyState(ThemeData theme, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: theme.dividerColor),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}