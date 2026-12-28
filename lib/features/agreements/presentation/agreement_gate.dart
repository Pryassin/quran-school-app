import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_load_error.dart';
import '../../../core/widgets/app_text_link.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../auth/providers/session_provider.dart';
import '../providers/agreement_provider.dart';
import 'agreement_form.dart';
import 'widgets/agreement_result.dart';

/// Asks the parent about each child before the rest of the app opens. The
/// backend checks the same rules when the school opens an account.
class AgreementGate extends ConsumerStatefulWidget {
  final Widget child;

  const AgreementGate({super.key, required this.child});

  @override
  ConsumerState<AgreementGate> createState() => _AgreementGateState();
}

class _AgreementGateState extends ConsumerState<AgreementGate> {
  /// Whether a parent who refused reads the page once more.
  bool _isReadingAgain = false;

  @override
  Widget build(BuildContext context) {
    final agreements = ref.watch(myAgreementsProvider);
    final mine = agreements.value;
    if (mine == null) {
      return Scaffold(
        body: SafeArea(
          child: agreements.isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                    semanticsLabel: t('Loading'),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: AppLoadError(
                        error: agreements.error,
                        message: t('Your agreements could not be loaded'),
                        onRetry: () => ref.invalidate(myAgreementsProvider),
                      ),
                    ),
                    _logout(),
                  ],
                ),
        ),
      );
    }

    if (mine.nextQuestion case final child?) {
      return AgreementForm(
        // A new page for each child, with an empty box.
        key: ValueKey(child.id ?? child.studentId),
        child: child,
        onRefused: () {},
      );
    }

    if (mine.children.isEmpty && (mine.hasRefused || !mine.hasAnswered)) {
      if (mine.hasRefused && !_isReadingAgain) {
        return AgreementResult(
          isAgreed: false,
          title: t('No account'),
          messages: [
            t(
              'You did not agree, so the school will not open an account for '
              'your child.',
            ),
            t('We did not keep your child’s name.'),
          ],
          button: AppWideButton(
            label: t('Read it again'),
            onPressed: () => setState(() => _isReadingAgain = true),
          ),
          link: _logout(),
        );
      }
      return AgreementForm(
        onRefused: () => setState(() => _isReadingAgain = false),
      );
    }

    return widget.child;
  }

  AppTextLink _logout() => AppTextLink(
    label: t('Log Out'),
    onTap: () => ref.read(sessionProvider.notifier).logout(),
  );
}
