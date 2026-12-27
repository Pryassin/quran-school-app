import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/student/presentation/student_home_screen.dart';

class AssahabaApp extends StatelessWidget {
  const AssahabaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assahaba Education',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Temporary entry point until GoRouter + Auth are wired up
      home: const StudentHomeScreen(),
    );
  }
}
