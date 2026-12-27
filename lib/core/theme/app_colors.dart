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

  static const newsCardBorder = Color(0xFFBCBCBC);

  // Assignment status badges — not from Figma.
  static const statusPending = Color(0xFFFF9800);
  static const statusSubmitted = Color(0xFF2196F3);
  static const statusGraded = Color(0xFF4CAF50);

  // Icon Accents — not verified against Figma. The tile icons are
  // Iconly Glass SVGs, so their colors come from the SVG files.
  static const iconCoral = Color(0xFFF2736C);
  static const iconPurple = Color(0xFF9C6BFF);
  static const iconBlue = Color(0xFF4A7FF7);
  static const iconMint = Color(0xFF4CD964);
  static const accentLime = Color(0xFF8BC34A);
}
