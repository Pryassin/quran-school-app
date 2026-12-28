import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/app_inline_note.dart';
import '../../../core/widgets/app_messenger.dart';
import '../../../core/widgets/app_outline_button.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../core/widgets/skeleton_bone.dart';
import '../../profile/presentation/widgets/profile_row.dart';
import '../data/agreement.dart';
import '../providers/agreement_provider.dart';
import 'agreement_errors.dart';
import 'agreement_form.dart';
import 'agreements_screen.dart';
import 'widgets/agreement_text_card.dart';

const _path = '/parent/profile/agreements';

/// One agreement of the parent, with the choice to withdraw it.
class AgreementScreen extends ConsumerWidget {
  final String id;

  /// Asks to agree again, instead of showing the agreement.
  final bool isAgreeing;

  const AgreementScreen({super.key, required this.id, this.isAgreeing = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agreements = ref.watch(myAgreementsProvider);
    final child = agreements.value?.children
        .where((item) => item.id == id)
        .firstOrNull;
    if (isAgreeing && child != null) {
      return AgreementForm(
        child: child,
        onBack: () => context.go('$_path/$id'),
        onAgreed: () => context.go('$_path/$id'),
      );
    }
    return AppAsyncScreen(
      value: agreements,
      title: t('Agreement'),
      onBack: () => context.go(_path),
      errorMessage: t('Your agreements could not be loaded'),
      onRetry: () => ref.invalidate(myAgreementsProvider),
      skeleton: const Padding(
        padding: EdgeInsets.fromLTRB(16, 72, 16, 0),
        child: SkeletonBone(width: double.infinity, height: 240, radius: 12),
      ),
      builder: (_) => child == null
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppInlineNote(t('This agreement was not found')),
            )
          : _Details(child: child),
    );
  }
}

class _Details extends ConsumerStatefulWidget {
  final Agreement child;

  const _Details({required this.child});

  @override
  ConsumerState<_Details> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<_Details> {
  bool _isSending = false;

  Future<void> _withdraw() async {
    final child = widget.child;
    final name = {'name': child.firstName};
    final isConfirmed = await showConfirmDialog(
      context,
      title: t('Withdraw your agreement?'),
      message: child.hasAccount
          ? t(
              '{name} will no longer be able to log in, and the school will be '
              'told. You can agree again later.',
              name,
            )
          : t(
              'The school will not be able to open an account for {name}. You '
              'can agree again later.',
              name,
            ),
      confirmLabel: t('Withdraw'),
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    // The parent can leave the page before the answer arrives.
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _isSending = true);
    try {
      await container.read(agreementRepositoryProvider).withdraw(child.id!);
    } on DioException catch (error) {
      messenger.showMessage(describeAgreementError(error));
    } finally {
      container.invalidate(myAgreementsProvider);
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final name = {'name': child.firstName};
    final date = child.decidedAt!;
    final time = TimeOfDay.fromDateTime(date);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        AppCard(
          child: Column(
            spacing: 16,
            children: [
              _Line(label: t('Your child'), value: child.childName),
              _Line(
                label: switch (child.status) {
                  AgreementStatus.withdrawn => t('Withdrawn by'),
                  AgreementStatus.refused => t('Refused by'),
                  _ => t('Agreed by'),
                },
                value: child.parentName ?? '',
              ),
              _Line(
                label: t('Date and time'),
                value:
                    '${formatLongDate(date)}, '
                    '${time.hour.toString().padLeft(2, '0')}:'
                    '${time.minute.toString().padLeft(2, '0')}',
              ),
              _Line(
                label: t('Text you read'),
                value: t('Version {version}, {language}', {
                  'version': child.textVersion!,
                  'language': child.language == 'fr'
                      ? t('French')
                      : t('English'),
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ProfileRow(
          icon: 'format_list',
          label: t('Read the text again'),
          onTap: () => context.go('$_path/${child.id}/text'),
        ),
        const SizedBox(height: 12),
        ProfileRow(
          icon: 'lock',
          label: t('Privacy policy'),
          onTap: () => context.push('/parent/privacy'),
        ),
        const SizedBox(height: 20),
        Text(
          !child.isAgreed
              ? describeBlocked(child)
              : child.hasAccount
              ? t(
                  'You can withdraw your agreement at any time. {name} will '
                  'then no longer be able to log in, and the school will be '
                  'told.',
                  name,
                )
              : t(
                  'You can withdraw your agreement at any time. The school '
                  'will then not be able to open an account for {name}.',
                  name,
                ),
          style: AppTypography.listBody,
        ),
        const SizedBox(height: 16),
        if (child.isAgreed)
          AppOutlineButton(
            label: t('Withdraw my agreement'),
            color: AppColors.error,
            onPressed: _isSending ? null : _withdraw,
          )
        else
          AppWideButton(
            label: t('Agree again'),
            onPressed: () => context.go('$_path/${child.id}/agree'),
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;

  const _Line({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.field.copyWith(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.field,
            ),
          ),
        ],
      ),
    );
  }
}

/// The text the parent agreed to, to read it once more.
class AgreementTextScreen extends StatelessWidget {
  final VoidCallback onBack;

  const AgreementTextScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppScreenHeader(title: t('Agreement'), onBack: onBack),
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: AgreementTextCard(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
