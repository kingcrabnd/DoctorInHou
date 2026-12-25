import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/l10n/locale_controller.dart';
import 'package:doctor_in_hou/core/router/app_router.dart';
import 'package:doctor_in_hou/core/theme/app_theme.dart';
import 'package:doctor_in_hou/core/theme/theme_controller.dart';
import 'package:doctor_in_hou/l10n/app_localizations.dart';

/// Root application widget configured with GoRouter, Material 3 themes, and i18n.
class DoctorInHouApp extends ConsumerWidget {
  const DoctorInHouApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.showDebugBanner,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
