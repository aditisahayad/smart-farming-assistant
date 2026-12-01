import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/di/dependency_injection.dart';
import '../core/l10n/app_localizations.dart';
import '../core/l10n/supported_locales.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class SmartFarmingApp extends ConsumerWidget {
  const SmartFarmingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final currentLocale = ref.watch(currentLocaleProvider);

    return MaterialApp.router(
      title: 'Smart Farming Assistant',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      locale: currentLocale,
      supportedLocales: SupportedLocales.all.map((info) => info.locale).toList(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Enforce script-appropriate text direction (e.g. Urdu, Kashmiri RTL)
        final textDir = SupportedLocales.getTextDirection(currentLocale.languageCode);
        return Directionality(
          textDirection: textDir,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
