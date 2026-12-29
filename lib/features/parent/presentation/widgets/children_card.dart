import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inline_note.dart';
import '../../../../core/widgets/app_user_avatar.dart';
import '../../../../core/widgets/skeleton_bone.dart';
import '../../../../shared/widgets/person_tile.dart';
import '../../providers/parent_provider.dart';
import 'no_children_message.dart';

/// The children of the parent, on the Profile tab.
class ChildrenCard extends ConsumerWidget {
  const ChildrenCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: switch (ref.watch(childrenProvider)) {
        AsyncValue(value: final children?) when children.isEmpty =>
          AppInlineNote(NoChildrenMessage.text),
        AsyncValue(value: final children?) => Column(
          spacing: 16,
          children: [
            for (final child in children)
              PersonTile(
                // TODO: Show the photo of the child once the API has it
                photo: AppUserAvatar(
                  name: child.fullName,
                  photoId: null,
                  size: 40,
                ),
                name: child.fullName,
                detail: t('Student'),
              ),
          ],
        ),
        AsyncValue(isLoading: true) => const Align(
          alignment: Alignment.centerLeft,
          child: SkeletonBone(width: 160, height: 40),
        ),
        _ => AppInlineNote(
          t('Your children could not be loaded'),
          onRetry: () => ref.invalidate(childrenProvider),
        ),
      },
    );
  }
}
