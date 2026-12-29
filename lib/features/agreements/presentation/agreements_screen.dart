import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_outline_button.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_user_avatar.dart';
import '../../../core/widgets/skeleton_bone.dart';
import '../../../shared/widgets/person_tile.dart';
import '../data/agreement.dart';
import '../providers/agreement_provider.dart';

const _path = '/parent/profile/agreements';

/// "My agreements" on the Profile tab: one for each child.
class AgreementsScreen extends ConsumerWidget {
  const AgreementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(myAgreementsProvider),
      title: t('My agreements'),
      onBack: () => context.go('/parent/profile'),
      errorMessage: t('Your agreements could not be loaded'),
      onRetry: () => ref.invalidate(myAgreementsProvider),
      skeleton: const Padding(
        padding: EdgeInsets.fromLTRB(16, 72, 16, 0),
        child: SkeletonBone(width: double.infinity, height: 72, radius: 12),
      ),
      builder: (mine) => AppRefreshIndicator(
        onRefresh: () => ref.refresh(myAgreementsProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(
              t(
                'One agreement for each child. Open one to read it or to '
                'withdraw it.',
              ),
              style: AppTypography.listBody,
            ),
            for (final child in mine.children) ...[
              const SizedBox(height: 12),
              _AgreementCard(child: child),
            ],
            const SizedBox(height: 16),
            AppOutlineButton(
              icon: Icons.add,
              label: mine.children.isEmpty
                  ? t('Agree for a child')
                  : t('Agree for another child'),
              onPressed: () => context.go('$_path/new'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgreementCard extends StatelessWidget {
  final Agreement child;

  const _AgreementCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final date = {'date': formatLongDate(child.decidedAt!)};
    final (detail, badge) = switch (child.status) {
      AgreementStatus.agreed => (t('Agreed on {date}', date), t('Agreed')),
      AgreementStatus.withdrawn => (
        t('Withdrawn on {date}', date),
        t('Withdrawn'),
      ),
      _ => (t('Refused on {date}', date), t('Refused')),
    };
    return AppCard(
      onTap: () => context.go('$_path/${child.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          PersonTile(
            photo: AppUserAvatar(
              name: child.childName,
              photoId: null,
              size: 40,
            ),
            name: child.childName,
            detail: detail,
            trailing: AppBadge(
              label: badge,
              color: child.isAgreed ? AppColors.selectedBg : AppColors.absentBg,
            ),
          ),
          if (!child.isAgreed)
            Text(describeBlocked(child), style: AppTypography.listBody),
        ],
      ),
    );
  }
}

/// What it means that there is no agreement anymore.
String describeBlocked(Agreement child) => child.hasAccount
    ? t('{name} can no longer log in. The school has been told.', {
        'name': child.firstName,
      })
    : t('The school cannot open an account for {name}.', {
        'name': child.firstName,
      });
