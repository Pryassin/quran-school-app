import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Circle with the initials of [name], where the design has a photo.
class AppInitialsAvatar extends StatelessWidget {
  final String name;
  final double size;

  /// Covers the initials with gray.
  final bool isFaded;

  const AppInitialsAvatar({
    super.key,
    required this.name,
    required this.size,
    this.isFaded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.selectedBg,
      ),
      foregroundDecoration: isFaded
          ? const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x807C7C7C),
            )
          : null,
      child: ExcludeSemantics(
        child: Text(
          _initials(name),
          textScaler: TextScaler.noScaling,
          style: AppTypography.cardTitle.copyWith(
            color: AppColors.primaryGreen,
          ),
        ),
      ),
    );
  }

  /// "Dr. Mohamed Abdelli" becomes "MA".
  static String _initials(String name) {
    final words = [
      for (final word in name.trim().split(RegExp(r'\s+')))
        if (word.isNotEmpty && !word.endsWith('.')) word.characters.first,
    ];
    if (words.length < 2) return words.join().toUpperCase();
    return '${words.first}${words.last}'.toUpperCase();
  }
}
