import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../auth/providers/session_provider.dart';
import '../providers/profile_provider.dart';
import 'widgets/delete_account_row.dart';
import 'widgets/personal_info_card.dart';
import 'widgets/profile_photo.dart';
import 'widgets/profile_row.dart';
import 'widgets/settings_rows.dart';

/// Profile tab, from the Figma section "Profile".
// TODO: Add the Password row of the design
class ProfileScreen extends ConsumerWidget {
  /// Above the personal information.
  final List<Widget> details;

  /// Loads [details] again.
  final Future<void> Function()? onRefresh;

  const ProfileScreen({super.key, this.details = const [], this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final fullName = session?.fullName ?? '';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppRefreshIndicator(
          onRefresh: () => Future.wait([
            ref.refresh(profileProvider.future),
            ?onRefresh?.call(),
          ]),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                    colorFilter: AppColors.patternFilter,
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
                      ...details,
                      Text(
                        t('Personal information'),
                        style: AppTypography.field,
                      ),
                      const PersonalInfoCard(),
                      const SizedBox(height: 4),
                      Text(t('Other'), style: AppTypography.field),
                      ProfileRow(
                        icon: 'user',
                        label: switch (session?.role) {
                          'Student' => t('Student ID'),
                          'Teacher' => t('Teacher ID'),
                          'Parent' => t('Parent ID'),
                          _ => t('User ID'),
                        },
                        value: session?.username ?? '',
                      ),
                      const LanguageRow(),
                      const DarkModeRow(),
                      const DeleteAccountRow(),
                      ProfileRow(
                        icon: 'logout',
                        label: t('Log Out'),
                        color: AppColors.error,
                        onTap: () =>
                            ref.read(sessionProvider.notifier).logout(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
