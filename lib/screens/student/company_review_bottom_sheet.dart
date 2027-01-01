import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/student/company_review_controller.dart';

class CompanyReviewBottomSheet extends StatelessWidget {
  final String companyId;

  const CompanyReviewBottomSheet({
    super.key,
    required this.companyId,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize the controller created in Part 1
    final controller = Get.put(CompanyReviewController());
    
    // Reset the observable states in case the sheet was opened previously
    controller.rating.value = 5.0;
    controller.comment.value = '';

    final theme = Theme.of(context);
    const primaryColor = Color(0xFF6D28D9);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Rate your Experience',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < controller.rating.value ? Icons.star : Icons.star_border,
                        color: primaryColor,
                        size: 40,
                      ),
                      onPressed: () => controller.rating.value = index + 1.0,
                    );
                  }),
                )),
            const SizedBox(height: 20),
            TextField(
              onChanged: (value) => controller.comment.value = value,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write your comment here...',
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.dividerColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.dividerColor.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: primaryColor),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: Obx(() => ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () async {
                            await controller.submitReview(companyId);
                            if (Get.isBottomSheetOpen ?? false) {
                              Get.back(); // Automatically dismiss on completion
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: controller.isSubmitting.value
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Submit Review', style: TextStyle(fontWeight: FontWeight.bold)),
                  )),
            ),
          ],
        ),
      ),
    );
  }
}