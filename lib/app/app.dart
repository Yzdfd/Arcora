import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:arcora/app/router.dart';
import 'package:arcora/core/constants/app_constants.dart';
import 'package:arcora/core/providers/theme_provider.dart';
import 'package:arcora/core/theme/app_theme.dart';

/// Widget akar aplikasi: tema terang/gelap, lokalisasi Indonesia, dan router.
class ArcoraApp extends ConsumerWidget {
  const ArcoraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      themeAnimationDuration: const Duration(milliseconds: 300),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
