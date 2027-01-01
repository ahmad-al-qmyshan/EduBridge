import 'package:edubridge/screens/company/manage_opportunities_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/opportunity_model.dart';
import 'add_opportunity_screen.dart';

class ManageOpportunitiesScreen extends StatelessWidget {
  const ManageOpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ManageOpportunitiesController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('opportunities'.tr),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const AddOpportunityScreen()),
        backgroundColor: const Color(0xFF6D28D9),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          'post_new_opportunity'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF6D28D9)));
        }

        if (controller.opportunities.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.work_off_outlined, size: 80, color: theme.dividerColor),
                const SizedBox(height: 16),
                Text(
                  'no_opportunities_posted'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 80), // bottom padding for FAB
          itemCount: controller.opportunities.length,
          itemBuilder: (context, index) {
            final opp = controller.opportunities[index];
            return _buildOpportunityCard(opp, theme, controller);
          },
        );
      }),
    );
  }

  Widget _buildOpportunityCard(OpportunityModel opp, ThemeData theme, ManageOpportunitiesController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    opp.title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: opp.isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    opp.isActive ? 'active'.tr : 'inactive'.tr,
                    style: TextStyle(
                      color: opp.isActive ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.location_on_outlined, opp.location, theme),
            const SizedBox(height: 6),
            _buildInfoRow(Icons.work_outline, opp.type, theme),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text('active_status'.tr, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
                    Switch(
                      value: opp.isActive,
                      onChanged: (val) => controller.toggleOpportunityStatus(opp.id, opp.isActive),
                      activeColor: const Color(0xFF6D28D9),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Color(0xFF6D28D9)),
                      tooltip: 'edit_profile'.tr,
                      onPressed: () => _showEditDialog(opp, controller),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      tooltip: 'delete'.tr,
                      onPressed: () => controller.confirmDelete(opp.id),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(OpportunityModel opp, ManageOpportunitiesController controller) {
    final title = TextEditingController(text: opp.title);
    final location = TextEditingController(text: opp.location);
    final description = TextEditingController(text: opp.description);
    final duration = TextEditingController(text: opp.duration);
    final salary = TextEditingController(text: opp.salary);
    Get.defaultDialog(
      title: 'edit_profile'.tr,
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, decoration: InputDecoration(labelText: 'title'.tr)),
          TextField(controller: location, decoration: InputDecoration(labelText: 'city'.tr)),
          TextField(controller: description, decoration: InputDecoration(labelText: 'description'.tr), maxLines: 3),
          TextField(controller: duration, decoration: InputDecoration(labelText: 'duration'.tr)),
          TextField(controller: salary, decoration: InputDecoration(labelText: 'salary'.tr)),
        ]),
      ),
      textConfirm: 'save'.tr,
      textCancel: 'cancel'.tr,
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFF6D28D9),
      onConfirm: () {
        if (title.text.trim().isEmpty) return;
        Get.back();
        controller.updateOpportunity(opp.id,
            title: title.text, location: location.text,
            description: description.text, duration: duration.text,
            salary: salary.text);
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String text, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}