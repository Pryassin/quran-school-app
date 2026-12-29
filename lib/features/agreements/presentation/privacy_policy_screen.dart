import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_screen_header.dart';

/// Everything the school keeps, and what a parent can ask for.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parts = [
      (
        t('What the school keeps'),
        t(
          'Your name, username and password. The password is stored so that '
          'nobody can read it.\n'
          'For your child: name, username, password, class, attendance, '
          'homework with its files, grades and teachers’ remarks.\n'
          'An email, a phone number, an address and a photo, only if they are '
          'added.\n'
          'Your agreements, with their date.',
        ),
      ),
      (
        t('Why the school keeps it'),
        t(
          'To teach your child, follow their progress and keep you informed. '
          'It is not used for anything else.',
        ),
      ),
      (
        t('Who can see your child’s information'),
        t(
          'You, your child, their teachers and the school’s admins. Other '
          'parents and other students cannot see it.',
        ),
      ),
      (
        t('How long it is kept'),
        t(
          'Everything about your child is deleted 30 days after your child '
          'leaves the school. Safety copies are deleted 14 days later. Your '
          'agreement is kept without the name of your child.',
        ),
      ),
      (
        t('What you can do'),
        t(
          'You can read and withdraw your agreement in your profile at any '
          'time. You can also ask the school to show, correct or delete what '
          'it keeps about your child.',
        ),
      ),
      (t('Questions'), t('Ask the school. It answers for this information.')),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppScreenHeader(
              title: t('Privacy policy'),
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/parent'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, (title, text)) in parts.indexed) ...[
                      if (index > 0) const SizedBox(height: 20),
                      Text(title, style: AppTypography.sectionTitle),
                      const SizedBox(height: 6),
                      Text(text, style: AppTypography.listBody),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
