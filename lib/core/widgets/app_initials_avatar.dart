import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Circle with [photo] or, without one, the initials of [name].
class AppInitialsAvatar extends StatelessWidget {
  final String name;
  final double size;
  final ImageProvider? photo;

  /// Covers the avatar with gray.
  final bool isFaded;

  const AppInitialsAvatar({
    super.key,
    required this.name,
    required this.size,
    this.photo,
    this.isFaded = false,
  });

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    final initials = ExcludeSemantics(
      child: Text(
        _initials(name),
        textScaler: TextScaler.noScaling,
        style: AppTypography.cardTitle.copyWith(
          color: AppColors.primaryGreen,
          fontSize: size > 60 ? size / 3 : null,
        ),
      ),
    );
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
      child: photo == null
          ? initials
          : ClipOval(
              child: Image(
                image: photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => Center(child: initials),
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
