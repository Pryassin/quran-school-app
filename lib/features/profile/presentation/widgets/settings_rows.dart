import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_check_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import 'profile_row.dart';

/// Changes the language of the app. The list is not in Figma.
class LanguageRow extends ConsumerWidget {
  const LanguageRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(settingsProvider).language;
    return ProfileRow(
      icon: 'language',
      label: t('Language'),
      value: chosen?.name ?? t('Same as the phone'),
      onTap: () => _choose(
        context,
        selected: chosen,
        options: {
          null: t('Same as the phone'),
          for (final language in AppLanguage.values) language: language.name,
        },
        onChanged: ref.read(settingsProvider.notifier).setLanguage,
      ),
    );
  }
}

/// Turns the dark colors on or off. The "Preference" row of the design.
class DarkModeRow extends ConsumerWidget {
  const DarkModeRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(settingsProvider).themeMode;
    final options = {
      ThemeMode.system: t('Same as the phone'),
      ThemeMode.dark: t('On'),
      ThemeMode.light: t('Off'),
    };
    return ProfileRow(
      icon: 'preference',
      label: t('Dark mode'),
      value: options[chosen],
      onTap: () => _choose(
        context,
        selected: chosen,
        options: options,
        onChanged: ref.read(settingsProvider.notifier).setThemeMode,
      ),
    );
  }
}

Future<void> _choose<T>(
  BuildContext context, {
  required T selected,
  required Map<T, String> options,
  required ValueChanged<T> onChanged,
}) => showAppSheet<void>(
  context,
  // The context of the list, so that it closes the list and not the page.
  Builder(
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final MapEntry(key: value, value: label) in options.entries)
              ListTile(
                title: Text(label, style: AppTypography.field),
                selected: value == selected,
                trailing: value == selected
                    ? AppCheckIcon(color: AppColors.primaryGreen)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  onChanged(value);
                },
              ),
          ],
        ),
      ),
    ),
  ),
);
