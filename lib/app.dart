import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/app_language.dart';
import 'core/router/app_router.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

class AssahabaApp extends ConsumerStatefulWidget {
  const AssahabaApp({super.key});

  @override
  ConsumerState<AssahabaApp> createState() => _AssahabaAppState();
}

class _AssahabaAppState extends ConsumerState<AssahabaApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The settings can follow the phone.
  @override
  void didChangePlatformBrightness() => setState(() {});

  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  /// Texts and colors are read while a widget builds, without a dependency
  /// on this one. So all of them build again when one of the two changes,
  /// and keep their state: open pages and typed text stay.
  void _apply(AppLanguage language, bool isDark) {
    if (AppLanguage.current == language && AppColors.isDark == isDark) return;
    AppLanguage.current = language;
    AppColors.isDark = isDark;
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final phone = WidgetsBinding.instance.platformDispatcher;
    final language =
        settings.language ??
        AppLanguage.fromCode(phone.locale.languageCode) ??
        AppLanguage.english;
    final isDark = switch (settings.themeMode) {
      ThemeMode.system => phone.platformBrightness == Brightness.dark,
      ThemeMode.light => false,
      ThemeMode.dark => true,
    };
    _apply(language, isDark);

    return AnnotatedRegion(
      // The clock and battery of the phone stay readable.
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: MaterialApp.router(
        title: t('The Companions School'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.current,
        locale: Locale(language.code),
        supportedLocales: [
          for (final language in AppLanguage.values) Locale(language.code),
        ],
        // The texts of Flutter itself, such as the calendar.
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: ref.watch(appRouterProvider),
      ),
    );
  }
}
