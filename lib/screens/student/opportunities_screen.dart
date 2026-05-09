import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/opportunities_controller.dart';
import '../../models/opportunity_model.dart';
import 'opportunity_details_screen.dart';
import 'package:edubridge/screens/notifications_screen.dart';

class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OpportunitiesController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('opportunities'.tr),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: const [
          NotificationBell(),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ========================================================
          // 2. Search and Filter Row
          // ========================================================
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildSearchAndFilter(context, theme, controller),
          ),
          const SizedBox(height: 10),

          // ========================================================
          // 3. Opportunities Count
          // ========================================================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Obx(() => Text(
                  "${controller.filteredOpportunities.length} ${'opportunities_found'.tr}",
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                )),
          ),
          const SizedBox(height: 16),

          // ========================================================
          // 4. Opportunities List
          // ========================================================
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
              }
              if (controller.filteredOpportunities.isEmpty) {
                return Center(child: Text('no_opportunities'.tr));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: controller.filteredOpportunities.length,
                itemBuilder: (context, index) {
                  final opportunity = controller.filteredOpportunities[index];
                  return InkWell(
                    onTap: () => Get.to(
                          () => OpportunityDetailsScreen(opportunity: opportunity),
                        ),
                    child: _buildOpportunityCard(theme, opportunity),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(BuildContext context, ThemeData theme, OpportunitiesController controller) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: controller.search,
            decoration: InputDecoration(
              hintText: 'search_opportunities'.tr,
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: theme.brightness == Brightness.light ? Colors.grey[200] : Colors.grey[800],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: () {
            _showFilterBottomSheet(context, controller);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Icon(Icons.filter_alt_outlined, color: theme.colorScheme.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildOpportunityCard(ThemeData theme, OpportunityModel opportunity) {
    return Card(
      elevation: 2,
      shadowColor: theme.shadowColor.withOpacity(0.1),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Company Logo
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.business, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                // Title and Type
                Expanded(
                  child: Text(
                    opportunity.title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(opportunity.type == 'Summer Internship' 
                      ? 'summer_internship'.tr 
                      : (opportunity.type == 'Cooperative Training' ? 'cooperative_training'.tr : opportunity.type.tr)), 
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  labelStyle: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              opportunity.companyName, 
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(opportunity.location, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                const SizedBox(width: 16),
                Icon(Icons.access_time_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${opportunity.duration} ${int.tryParse(opportunity.duration.toString()) == 1 ? 'month_single'.tr : 'months'.tr}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)), 
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  opportunity.salary, 
                  style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                ),
                Text(
                  opportunity.major, 
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context, OpportunitiesController controller) {
    final theme = Theme.of(context);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'filter'.tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Region Dropdown
            Obx(() => DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'region'.tr,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  value: controller.selectedRegion.value,
                  items: ['Riyadh', 'Makkah', 'Eastern', 'Asir', 'Madinah', 'Tabuk', 'Qassim', 'Hail', 'Jazan', 'Najran', 'Al Baha', 'Northern Borders', 'Al Jouf']
                      .map((val) => DropdownMenuItem(value: val, child: Text(val.tr)))
                      .toList(),
                  onChanged: (val) => controller.selectedRegion.value = val,
                )),
            const SizedBox(height: 16),

            // Field Dropdown
            Obx(() => DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'field'.tr,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  value: controller.selectedField.value,
                  items: ['Computer Science & IT', 'Business & Administration', 'Engineering & Architecture', 'Health Sciences', 'Humanities & Arts', 'Sciences']
                      .map((val) => DropdownMenuItem(value: val, child: Text(val.tr)))
                      .toList(),
                  onChanged: (val) => controller.selectedField.value = val,
                )),
            const SizedBox(height: 16),

            // Type Dropdown
            Obx(() => DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'type'.tr,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  value: controller.selectedType.value,
                  items: ['Summer Internship', 'Cooperative Training']
                      .map((val) => DropdownMenuItem(value: val, child: Text(val.tr)))
                      .toList(),
                  onChanged: (val) => controller.selectedType.value = val,
                )),
            const SizedBox(height: 32),

            // Apply and Clear Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.clearFilters();
                      Get.back();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('clear'.tr),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.applyFilters();
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('apply'.tr),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}