import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sai_mate/core/ledger_language.dart';

import 'core/app_theme.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sai_mate/presentation/auth/auth_page.dart';
import 'package:sai_mate/presentation/theme_controller.dart';

class SaiMateApp extends ConsumerWidget {
  const SaiMateApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => LedgerLanguage(
    child: Builder(
      builder: (context) => MaterialApp(
        locale: Locale(context.english ? 'en' : 'my'),
        supportedLocales: const [Locale('my'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        title: context.tr('ဆိုင်မိတ်', 'Sai Mate'),
        themeMode: ref.watch(themeModeProvider),
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        builder: (context, child) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Theme.of(context).scaffoldBackgroundColor,
              statusBarIconBrightness: dark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness: dark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: Theme.of(context)
                  .scaffoldBackgroundColor,
              systemNavigationBarIconBrightness: dark
                  ? Brightness.light
                  : Brightness.dark,
              systemStatusBarContrastEnforced: false,
              systemNavigationBarContrastEnforced: false,
            ),
            child: child!,
          );
        },
        home: const AuthGate(),
      ),
    ),
  );
}

class MyApp extends SaiMateApp {
  const MyApp({super.key});
}
