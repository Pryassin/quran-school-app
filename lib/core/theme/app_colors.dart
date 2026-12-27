import 'package:flutter/material.dart';

/// Colors measured from the Figma design (Student Home, node 1-19108)
/// on Dec 26, 2026. Every value below is the exact Figma fill.
/// Note: these are the Student Home values — other screens may use
/// different muted/text colors, so check before applying app-wide.
abstract final class AppColors {
  // Brand & Neutrals
  static const primaryGreen = Color(0xFF1E7F5C);
  static const textDark = Color(0xFF041330); // tile titles
  static const textBlack = Color(0xFF000000); // banner, News, headers
  static const textMuted = Color(0xFF49454F); // nav unselected labels
  static const navSelected = Color(0xFF121212); // nav selected label/icon
  static const background = Color(0xFFFFFFFF);
  static const navBarBg = Color(0xFFFEF7FF);
  // No nav bar border in Figma — navBarBorder removed.

  // Banner & Card Surfaces
  static const heroCardBg = Color(0xFFFEF5FF);
  static const heroCardBorder = Color(0xFFCAC4D0);
  static const cardCoral = Color(0xFFFDE8E8);
  static const cardPurple = Color(0xFFEFE5FF);
  static const cardBlue = Color(0xFFE8EFFD);
  static const cardMint = Color(0xFFD9FCDB);

  // Cards of the teacher's Home
  static const menuCoral = Color(0xFFFEF6F6);
  static const menuPurple = Color(0xFFF9F5FF);
  static const menuBlue = Color(0xFFF6F9FE);
  static const menuMint = Color(0xFFF0FEF1);

  static const newsCardBorder = Color(0xFFBCBCBC);

  // My Assignments (Figma node 1-20529)
  static const assignmentCardBg = Color(0xFFFEF7FF);
  static const assignmentText = Color(0xFF292D32);
  static const selectedBg = Color(0xFFD8F3E5);
  static const selectedText = Color(0xFF4A4459);
  static const selectedChipIcon = Color(0xFF40474E);
  static const unselectedSegmentText = Color(0xFF40474E);
  static const chipBorder = Color(0xFFB6BCC3);
  static const textSubtle = Color(0xFF979797);
  static const skeleton = Color(0xFFD4D4D4);
  static const skeletonLight = Color(0xFFF0F0F0);
  static const skeletonNavBar = Color(0xFFF2F2F2);
  static const skeletonCard = Color(0xFFF2F2F2);
  static const attachmentBg = Color(0xFFD6E3DF);
  static const attachmentText = Color(0xFF322E3D);
  static const cardText = Color(0xFF1D1B20);
  static const uploadBorder = Color(0xFFC8C8C8);
  // Not in Figma: keeps the white remove icon visible on light photos.
  static const photoButtonBg = Color(0x80000000);

  // My Attendance (Figma node 1-19694)
  static const absenceCardBg = Color(0xFFFAF9FA);
  static const absentBg = Color(0xFFF3D8D8);
  static const absentRowBg = Color(0xFFFCEEEE);

  static const dialogBg = Color(0xFFEEEEEE);

  // Teacher: homework and grading
  static const pendingBg = Color(0xFFFDE5BD);
  static const feedbackBg = Color(0xFFE9E7EC);

  // My progress, My Groups and My Schedule
  static const gradeGreen = Color(0xFF3DA870);
  static const panelBg = Color(0xFFEBEBEB);

  // Login (Figma section "Login"). The red is the one of "Log Out".
  static const error = Color(0xFFF30C0C);
  static const fieldHint = Color(0xFF757575);

  // Icon Accents — not verified against Figma. The tile icons are
  // Iconly Glass SVGs, so their colors come from the SVG files.
  static const iconCoral = Color(0xFFF2736C);
  static const iconPurple = Color(0xFF9C6BFF);
  static const iconBlue = Color(0xFF4A7FF7);
  static const iconMint = Color(0xFF4CD964);
  static const accentLime = Color(0xFF8BC34A);
}
