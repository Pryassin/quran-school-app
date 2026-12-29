import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_typography.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../profile/presentation/widgets/profile_row.dart';
import '../providers/parent_provider.dart';
import 'widgets/children_card.dart';
import '../../../core/l10n/app_language.dart';

/// Profile tab of a parent, with their children.
class ParentProfileScreen extends ConsumerWidget {
  const ParentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ProfileScreen(
    details: [
      Text(t('My Children'), style: AppTypography.field),
      const ChildrenCard(),
      ProfileRow(
        icon: 'lock',
        label: t('My agreements'),
        onTap: () => context.go('/parent/profile/agreements'),
      ),
      const SizedBox(height: 4),
    ],
    onRefresh: () => ref.refresh(childrenProvider.future),
  );
}
