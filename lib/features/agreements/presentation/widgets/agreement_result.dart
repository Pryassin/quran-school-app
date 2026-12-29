import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_text_link.dart';
import '../../../../core/widgets/app_wide_button.dart';

/// Shown after the parent agreed or refused.
class AgreementResult extends StatelessWidget {
  final bool isAgreed;
  final String title;
  final List<String> messages;
  final AppWideButton button;
  final AppTextLink? link;

  const AgreementResult({
    super.key,
    required this.isAgreed,
    required this.title,
    required this.messages,
    required this.button,
    this.link,
  });

  @override
  Widget build(BuildContext context) {
    final color = isAgreed ? AppColors.primaryGreen : AppColors.error;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 120, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.1),
                    border: Border.all(color: color, width: 2),
                  ),
                  child: isAgreed
                      ? SvgPicture.asset(
                          'assets/icons/check_large.svg',
                          colorFilter: AppColors.greenIconFilter,
                          width: 33,
                          height: 25.5,
                          excludeFromSemantics: true,
                        )
                      : Icon(Icons.close, size: 48, color: color),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.confirmationTitle,
              ),
              for (final message in messages) ...[
                const SizedBox(height: 14),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTypography.listBody,
                ),
              ],
              const SizedBox(height: 28),
              button,
              ?link,
            ],
          ),
        ),
      ),
    );
  }
}
