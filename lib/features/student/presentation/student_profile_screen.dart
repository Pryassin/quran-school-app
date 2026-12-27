import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chevron.dart';
import '../../auth/providers/session_provider.dart';
import 'widgets/personal_info_card.dart';
import 'widgets/profile_photo.dart';

/// Profile tab, from the Figma section "Profile".
class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  // Temporary feedback until the backend supports these actions.
  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final fullName = session?.fullName ?? '';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Stack(
            children: [
              Positioned(
                top: -44,
                left: 0,
                right: 0,
                // Ends above the rows, also on a wide screen.
                height: 240,
                child: SvgPicture.asset(
                  'assets/images/login_pattern.svg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topRight,
                  clipBehavior: Clip.hardEdge,
                  excludeFromSemantics: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 64, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Center(child: ProfilePhoto(name: fullName)),
                    Text(
                      fullName,
                      textAlign: TextAlign.center,
                      style: AppTypography.cardTitle.copyWith(
                        color: AppColors.navSelected,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Personal information',
                      style: AppTypography.field,
                    ),
                    const PersonalInfoCard(),
                    const SizedBox(height: 4),
                    const Text('Other', style: AppTypography.field),
                    _ProfileRow(
                      icon: 'user',
                      label: 'Student ID',
                      value: session?.username ?? '',
                    ),
                    for (final (icon, label) in const [
                      ('language', 'Language'),
                      ('preference', 'Preference'),
                      ('lock', 'Password'),
                      ('trash', 'Delete Account'),
                    ])
                      _ProfileRow(
                        icon: icon,
                        label: label,
                        onTap: () => _showComingSoon(context, label),
                      ),
                    _ProfileRow(
                      icon: 'logout',
                      label: 'Log Out',
                      color: AppColors.error,
                      onTap: () => ref.read(sessionProvider.notifier).logout(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma: 343 x 56, with a 24 px icon. Shows [value] or, when it can be
/// tapped, an arrow.
class _ProfileRow extends StatelessWidget {
  final String icon;
  final String label;
  final String? value;
  final Color color;
  final VoidCallback? onTap;

  const _ProfileRow({
    required this.icon,
    required this.label,
    this.value,
    this.color = AppColors.assignmentText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: 16,
        children: [
          SvgPicture.asset(
            'assets/icons/$icon.svg',
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          Expanded(
            child: Text(
              label,
              style: AppTypography.field.copyWith(color: color),
            ),
          ),
          if (value != null)
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppTypography.field.copyWith(color: AppColors.textMuted),
              ),
            ),
          if (onTap != null) const AppChevron(color: AppColors.primaryGreen),
        ],
      ),
    );
  }
}
