import 'package:edubridge/company_applications_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/application_model.dart';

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
          return _buildApplicationCard(theme, controller, app, showActions: isPending);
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

  Widget _buildApplicationCard(ThemeData theme, CompanyApplicationsController controller, ApplicationModel app, {required bool showActions}) {
    // Format the applied date smoothly (DD/MM/YYYY)
    final date = app.appliedDate;
    final dateStr = "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF2196F3).withOpacity(0.1),
                child: const Icon(Icons.person_outline, color: Color(0xFF2196F3)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.studentName ?? 'Unknown Student',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app.opportunityTitle ?? 'Opportunity Title',
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey[500]),
              const SizedBox(width: 6),
              Text("Applied on: $dateStr", style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
            ],
          ),
          if (showActions) ...[
            const Divider(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.updateApplicationStatus(app, 'Rejected'),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      side: const BorderSide(color: Colors.redAccent),
                      foregroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Reject', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.updateApplicationStatus(app, 'Accepted'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      backgroundColor: const Color(0xFF2196F3),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Accept', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}