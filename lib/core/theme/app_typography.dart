import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  // Figma uses Rubik everywhere on the Student Home screen.
  // The one exception is the button label, which is Inter.
  // Both are bundled in assets/fonts and declared in pubspec.yaml.
  static const String fontFamily = 'Rubik';

  // letterSpacing is set to 0 everywhere because Text otherwise inherits
  // Material's default spacing, which the design does not have.

  // News header: Rubik Medium 16, #000000.
  static TextStyle get sectionTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.textBlack,
    height: 1.185,
  );

  // Banner title: Rubik Semi Bold 20, line height 128.3%.
  // Base color black; the highlighted word uses primaryGreen.
  static TextStyle get bannerTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.textBlack,
    height: 1.28,
  );

  // Tile title: Rubik Semi Bold 18, line height 28, #041330.
  static TextStyle get tileTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
    height: 28 / 18,
  );

  // Banner subtitle: Rubik Regular 12, line height 128.3%, #000000.
  static TextStyle get bodyMuted => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    letterSpacing: 0,
    color: AppColors.textBlack,
    height: 1.28,
  );

  // Button label: Inter Semi Bold 10, line height 128.3%.
  static TextStyle get buttonLabel => const TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    height: 1.283,
  );

  // School name next to the logo: Rubik Semi Bold 14.
  static TextStyle get brandTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryGreen,
    height: 1.283,
  );

  // Line under the school name: Rubik Regular 8.
  static TextStyle get brandSubtitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 8,
    letterSpacing: 0,
    color: AppColors.navSelected,
    height: 1.283,
  );

  // News card caption: Rubik Medium 13.
  static TextStyle get newsTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.textBlack,
    height: 1.185,
  );

  // Screen title in the header: Rubik Regular 18, #000000.
  static TextStyle get screenTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    letterSpacing: 0,
    color: AppColors.textBlack,
    height: 24 / 18,
  );

  // Segments and filter chips: Material label large, Roboto Medium 14/20.
  static TextStyle get controlLabel => const TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  // Assignment card title: Rubik Medium 18.
  static TextStyle get cardTitle => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    height: 21 / 18,
  );

  // Teacher, date and "Instructions:" on the assignment card: Rubik 14.
  static TextStyle get cardMeta => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0,
    height: 17 / 14,
  );

  // Instructions on the assignment card: Rubik Regular 14, line height 19.
  static TextStyle get cardBody => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0,
    height: 19 / 14,
  );

  // "See more" on the assignment card: Rubik Medium 10.
  static TextStyle get cardAction => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: Colors.white,
    height: 1.283,
  );

  // Full-width button: Rubik Medium 14, line height 20.
  static TextStyle get wideButtonLabel => const TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
    color: Colors.white,
    height: 20 / 14,
  );

  // File tiles on the assignment details: Rubik Regular 9.
  static TextStyle get attachment => TextStyle(
    fontFamily: fontFamily,
    fontSize: 9,
    letterSpacing: 0,
    color: AppColors.attachmentText,
    height: 12 / 9,
  );

  // Title on the written answer card: Rubik Medium 16, line height 24.
  static TextStyle get answerTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    letterSpacing: 0.15,
    fontWeight: FontWeight.w500,
    color: AppColors.cardText,
    height: 24 / 16,
  );

  // "Upload IMG", "Upload PDF" and "Add": Rubik Regular 11, line height 24.
  static TextStyle get uploadLabel => TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    letterSpacing: 0.15,
    color: AppColors.navSelected,
    height: 24 / 11,
  );

  // Black upload button and file size: Rubik Regular 10.
  static TextStyle get caption => TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    letterSpacing: 0,
    color: AppColors.navSelected,
    height: 1.283,
  );

  // Second line of a list card: Rubik Regular 14, line height 20.
  static TextStyle get listBody => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0.25,
    color: AppColors.cardText,
    height: 20 / 14,
  );

  // "Absent" badge: Rubik Regular 9.
  static TextStyle get badge => TextStyle(
    fontFamily: fontFamily,
    fontSize: 9,
    letterSpacing: 0,
    color: AppColors.selectedText,
    height: 1.185,
  );

  // "You're Doing Great", group and course names: Rubik Medium 20.
  static TextStyle get heading => TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.navSelected,
    height: 24 / 20,
  );

  // Text of a course or news page: Rubik Regular 14, line height 20.
  static TextStyle get article => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0,
    color: AppColors.textBlack,
    height: 20 / 14,
  );

  // Text editor title: Rubik Semi Bold 22, letter spacing 4%.
  static TextStyle get editorTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    letterSpacing: 0.88,
    fontWeight: FontWeight.w600,
    color: AppColors.navSelected,
    height: 28 / 22,
  );

  // Text editor body: Rubik Regular 14, line height 24, #121212 at 82%.
  static TextStyle get editorBody => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0,
    color: AppColors.editorText,
    height: 24 / 14,
  );

  // "Well Submitted": Rubik Semi Bold 24, letter spacing 4%.
  static TextStyle get confirmationTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    letterSpacing: 0.96,
    fontWeight: FontWeight.w600,
    color: AppColors.navSelected,
    height: 28 / 24,
  );

  // Empty and error screens: letter spacing 4%.
  static TextStyle get stateTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    letterSpacing: 0.72,
    fontWeight: FontWeight.w600,
    color: AppColors.navSelected,
    height: 28 / 18,
  );
  static TextStyle get stateMessage => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    letterSpacing: 0.48,
    color: AppColors.textSubtle,
    height: 18 / 12,
  );

  // "Try again": Rubik Bold 12.
  static TextStyle get stateAction => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    letterSpacing: 0.48,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryGreen,
    height: 18 / 12,
  );

  // "Welcome to The Companions School" on the login screen: Rubik Semi Bold 22.
  static TextStyle get loginTitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.textBlack,
    height: 26 / 22,
  );

  // Line under the login title: Rubik Regular 14.
  static TextStyle get loginSubtitle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: 17 / 14,
  );

  // Label and text of a form field: Rubik Regular 14, as on Profile.
  static TextStyle get field => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    letterSpacing: 0.5,
    color: AppColors.cardText,
    height: 17 / 14,
  );

  // Error and help lines on the login screen: Rubik Regular 12.
  static TextStyle get loginNote => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: 15 / 12,
  );
}
