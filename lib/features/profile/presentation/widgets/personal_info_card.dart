import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inline_note.dart';
import '../../../../core/widgets/skeleton_bone.dart';
import '../../providers/profile_provider.dart';

/// Email, phone and address of the user, with a button to edit them.
/// Figma: 24 px icons, 32 px apart.
class PersonalInfoCard extends ConsumerWidget {
  const PersonalInfoCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final details = profile.value;
    if (details == null && !profile.isLoading) {
      return AppCard(
        child: AppInlineNote(
          t('Your information could not be loaded'),
          onRetry: () => ref.invalidate(profileProvider),
        ),
      );
    }

    return Stack(
      children: [
        AppCard(
          child: Column(
            spacing: 32,
            children: [
              for (final (icon, label, value) in [
                ('email', t('Email'), details?.email),
                ('phone', t('Phone'), details?.phoneNumber),
                ('home', t('Address'), details?.address),
              ])
                _DetailRow(icon: icon, label: label, value: value),
            ],
          ),
        ),
        if (details != null)
          // The 48 px button leaves 12 px around its 24 px icon.
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              onPressed: () => context.go(
                '${GoRouterState.of(context).matchedLocation}/edit',
              ),
              tooltip: t('Edit personal information'),
              icon: SvgPicture.asset(
                'assets/icons/edit.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  AppColors.assignmentText,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String icon;
  final String label;

  /// Null while it loads, and empty when the user has not set it.
  final String? value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Row(
      children: [
        SvgPicture.asset(
          'assets/icons/$icon.svg',
          colorFilter: AppColors.iconFilter,
          width: 24,
          height: 24,
          semanticsLabel: label,
        ),
        const SizedBox(width: 16),
        if (value == null)
          const SkeletonBone(width: 160, height: 16)
        else
          Expanded(
            child: Text(
              value.isEmpty ? t('Not added yet') : value,
              style: AppTypography.field.copyWith(
                color: value.isEmpty
                    ? AppColors.fieldHint
                    : AppColors.assignmentText,
              ),
            ),
          ),
        // Room for the edit button.
        const SizedBox(width: 40),
      ],
    );
  }
}
