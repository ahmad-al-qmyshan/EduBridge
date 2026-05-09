import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InstructorProfileScreen extends StatelessWidget {
  const InstructorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('profile'.tr),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Center(
        child: Text(
          'Instructor Profile Screen - Placeholder',
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}