import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: AppTypography.fontFamily,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          surface: AppColors.background,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.navBarBg,
          elevation: 0,
          indicatorColor: Colors.transparent,
          // Figma bottom nav: labels Rubik 12, letter spacing 0.5,
          // line height 16. Selected #121212, unselected #49454F.
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 12,
              height: 16 / 12,
              letterSpacing: 0.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color:
                  selected ? AppColors.navSelected : AppColors.textMuted,
            );
          }),
        ),
      );
}
