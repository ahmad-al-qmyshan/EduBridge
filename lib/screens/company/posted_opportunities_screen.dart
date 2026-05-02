import 'package:edubridge/posted_opportunities_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/opportunity_model.dart';

class PostedOpportunitiesScreen extends StatelessWidget {
  const PostedOpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PostedOpportunitiesController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Posted Opportunities'),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF2196F3)),
          );
        }

        if (controller.postedOpportunities.isEmpty) {
          return _buildEmptyState(theme);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20.0),
          itemCount: controller.postedOpportunities.length,
          itemBuilder: (context, index) {
            final opportunity = controller.postedOpportunities[index];
            return _buildOpportunityCard(opportunity, theme);
          },
        );
      }),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_off_outlined, size: 80, color: theme.dividerColor),
            const SizedBox(height: 16),
            Text(
              "You haven't posted any opportunities yet",
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpportunityCard(OpportunityModel opp, ThemeData theme) {
    // Format the date simply (DD/MM/YYYY)
    final dateStr = opp.createdAt != null
        ? "${opp.createdAt!.day.toString().padLeft(2, '0')}/${opp.createdAt!.month.toString().padLeft(2, '0')}/${opp.createdAt!.year}"
        : "N/A";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          opp.title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(Icons.school_outlined, opp.major, theme),
              const SizedBox(height: 6),
              _buildInfoRow(Icons.location_on_outlined, opp.location, theme),
              const SizedBox(height: 6),
              _buildInfoRow(Icons.work_outline, opp.type, theme),
              const SizedBox(height: 16),
              Text(
                "Posted on: $dateStr",
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          // Future action: Navigate to view applications for this specific opportunity
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}