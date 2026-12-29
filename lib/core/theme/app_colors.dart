import 'package:flutter/material.dart';

/// Colors measured from the Figma design (Student Home, node 1-19108)
/// on Dec 26, 2026. Every value below is the exact Figma fill.
/// Note: these are the Student Home values — other screens may use
/// different muted/text colors, so check before applying app-wide.
///
/// The dark colors are not in Figma. They are the ones of the admin website.
abstract final class AppColors {
  /// Only the app itself changes it, and then builds every screen again.
  static bool isDark = false;

  static Color _pick(Color light, Color dark) => isDark ? dark : light;

  // Behind white text, in light and dark. [primaryGreen] and [error] are for
  // text and icons, and are brighter in the dark.
  static const greenFill = Color(0xFF1E7F5C);
  static Color get errorFill => _pick(error, const Color(0xFFB3261E));
  static Color get darkFill => _pick(navSelected, const Color(0xFF4A4651));

  static Color get editorText =>
      _pick(const Color(0xD1121212), const Color(0xE6F3F1F5));

  /// [color] as chosen for the text of a homework, bright enough for the dark.
  static Color readable(Color color) {
    if (!isDark) return color;
    final hsl = HSLColor.fromColor(color);
    return hsl.lightness >= 0.7 ? color : hsl.withLightness(0.7).toColor();
  }

  static ColorFilter _filter(Color color) =>
      ColorFilter.mode(color, BlendMode.srcIn);
  static ColorFilter get iconFilter => _filter(assignmentText);
  static ColorFilter get greenIconFilter => _filter(primaryGreen);
  static ColorFilter get errorIconFilter => _filter(error);

  /// For the cubes behind the logo and the photos.
  static ColorFilter get patternFilter =>
      _filter(_pick(const Color(0xFFEFEFEF), const Color(0x14FFFFFF)));

  // Brand & Neutrals
  static Color get primaryGreen =>
      _pick(const Color(0xFF1E7F5C), const Color(0xFF66CFA5));
  static Color get textDark =>
      _pick(const Color(0xFF041330), const Color(0xFFECEAF0)); // tile titles
  static Color get textBlack => _pick(
    const Color(0xFF000000),
    const Color(0xFFF3F1F5),
  ); // banner, News, headers
  static Color get textMuted => _pick(
    const Color(0xFF49454F),
    const Color(0xFFB5B0BC),
  ); // nav unselected labels
  static Color get navSelected => _pick(
    const Color(0xFF121212),
    const Color(0xFFF3F1F5),
  ); // nav selected label/icon
  static Color get background =>
      _pick(const Color(0xFFFFFFFF), const Color(0xFF131215));
  static Color get navBarBg =>
      _pick(const Color(0xFFFEF7FF), const Color(0xFF1C1B1F));
  // No nav bar border in Figma — navBarBorder removed.

  // Banner & Card Surfaces
  static Color get heroCardBg =>
      _pick(const Color(0xFFFEF5FF), const Color(0xFF232127));
  static Color get heroCardBorder =>
      _pick(const Color(0xFFCAC4D0), const Color(0xFF4B4752));
  static Color get cardCoral =>
      _pick(const Color(0xFFFDE8E8), const Color(0xFF4A2524));
  static Color get cardPurple =>
      _pick(const Color(0xFFEFE5FF), const Color(0xFF372B50));
  static Color get cardBlue =>
      _pick(const Color(0xFFE8EFFD), const Color(0xFF22314D));
  static Color get cardMint =>
      _pick(const Color(0xFFD9FCDB), const Color(0xFF1F4028));

  // Cards of the teacher's Home
  static Color get menuCoral =>
      _pick(const Color(0xFFFEF6F6), const Color(0xFF352021));
  static Color get menuPurple =>
      _pick(const Color(0xFFF9F5FF), const Color(0xFF2A223A));
  static Color get menuBlue =>
      _pick(const Color(0xFFF6F9FE), const Color(0xFF1E2838));
  static Color get menuMint =>
      _pick(const Color(0xFFF0FEF1), const Color(0xFF1B3021));

  static Color get newsCardBorder =>
      _pick(const Color(0xFFBCBCBC), const Color(0xFF4B4752));

  // My Assignments (Figma node 1-20529)
  static Color get assignmentCardBg =>
      _pick(const Color(0xFFFEF7FF), const Color(0xFF232127));
  static Color get assignmentText =>
      _pick(const Color(0xFF292D32), const Color(0xFFE4E1E8));
  static Color get selectedBg =>
      _pick(const Color(0xFFD8F3E5), const Color(0xFF1B4334));
  static Color get selectedText =>
      _pick(const Color(0xFF4A4459), const Color(0xFFE8E4EE));
  static Color get selectedChipIcon =>
      _pick(const Color(0xFF40474E), const Color(0xFFE8E4EE));
  static Color get unselectedSegmentText =>
      _pick(const Color(0xFF40474E), const Color(0xFFB5B0BC));
  static Color get chipBorder =>
      _pick(const Color(0xFFB6BCC3), const Color(0xFF6A6572));
  static Color get textSubtle =>
      _pick(const Color(0xFF979797), const Color(0xFF9A95A1));
  static Color get skeleton =>
      _pick(const Color(0xFFD4D4D4), const Color(0xFF3A3741));
  static Color get skeletonLight =>
      _pick(const Color(0xFFF0F0F0), const Color(0xFF26242A));
  static Color get skeletonNavBar =>
      _pick(const Color(0xFFF2F2F2), const Color(0xFF1C1B1F));
  static Color get skeletonCard =>
      _pick(const Color(0xFFF2F2F2), const Color(0xFF1F1D23));
  static Color get attachmentBg =>
      _pick(const Color(0xFFD6E3DF), const Color(0xFF2C3B36));
  static Color get attachmentText =>
      _pick(const Color(0xFF322E3D), const Color(0xFFD9D5DF));
  static Color get cardText =>
      _pick(const Color(0xFF1D1B20), const Color(0xFFE4E1E8));
  static Color get uploadBorder =>
      _pick(const Color(0xFFC8C8C8), const Color(0xFF6A6572));
  // Not in Figma: keeps the white remove icon visible on light photos.
  static const photoButtonBg = Color(0x80000000);

  // My Attendance (Figma node 1-19694)
  static Color get absenceCardBg =>
      _pick(const Color(0xFFFAF9FA), const Color(0xFF1F1D23));
  static Color get absentBg =>
      _pick(const Color(0xFFF3D8D8), const Color(0xFF5A2C2B));
  static Color get absentRowBg =>
      _pick(const Color(0xFFFCEEEE), const Color(0xFF3A2222));

  static Color get dialogBg =>
      _pick(const Color(0xFFEEEEEE), const Color(0xFF2A282E));

  // Teacher: homework and grading
  static Color get pendingBg =>
      _pick(const Color(0xFFFDE5BD), const Color(0xFF5A431A));
  static Color get feedbackBg =>
      _pick(const Color(0xFFE9E7EC), const Color(0xFF2A282E));

  // My progress, My Groups and My Schedule
  static Color get gradeGreen =>
      _pick(const Color(0xFF3DA870), const Color(0xFF66CFA5));
  static Color get panelBg =>
      _pick(const Color(0xFFEBEBEB), const Color(0xFF26242A));

  // Login (Figma section "Login"). The red is the one of "Log Out".
  static Color get error =>
      _pick(const Color(0xFFF30C0C), const Color(0xFFFF9B94));
  static Color get fieldHint =>
      _pick(const Color(0xFF757575), const Color(0xFF9A95A1));

  // Icon Accents — not verified against Figma. The tile icons are
  // Iconly Glass SVGs, so their colors come from the SVG files.
  static const iconCoral = Color(0xFFF2736C);
  static const iconPurple = Color(0xFF9C6BFF);
  static const iconBlue = Color(0xFF4A7FF7);
  static const iconMint = Color(0xFF4CD964);
  static const accentLime = Color(0xFF8BC34A);
}
