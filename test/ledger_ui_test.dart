import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sai_mate/core/app_theme.dart';
import 'package:sai_mate/core/ledger_language.dart';
import 'package:sai_mate/data/in_memory_shop_repository.dart';
import 'package:sai_mate/presentation/auth/auth_page.dart';
import 'package:sai_mate/presentation/shell/app_shell.dart';
import 'package:sai_mate/presentation/sale_cart_sheet.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/advanced_reports_page.dart';
import 'package:sai_mate/domain/shop_models.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'Language selection keeps sign-in fields and restores after restart',
    (t) async {
      Widget login() => ProviderScope(
        child: LedgerLanguage(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: const LoginPage(),
          ),
        ),
      );
      await t.pumpWidget(login());
      await t.pumpAndSettle();
      expect(find.text('ဝင်မည်'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'demo@example.com');
      await t.tap(find.text('English'));
      await t.pumpAndSettle();
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('demo@example.com'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(login());
      await t.pumpAndSettle();
      expect(find.text('Sign in'), findsOneWidget);
      await t.tap(find.text('မြန်မာ'));
      await t.pumpAndSettle();
      expect(find.text('ဝင်မည်'), findsOneWidget);
    },
  );
  for (final dark in [false, true]) {
    testWidgets(
      'Phone layout and sale shortcut in ${dark ? "dark" : "light"} mode',
      (t) async {
        t.view.physicalSize = const Size(360, 800);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              repositoryProvider.overrideWithValue(InMemoryShopRepository()),
              isOnlineProvider.overrideWithValue(true),
              transactionHistoryProvider.overrideWith(
                (ref) async => List.generate(
                  4,
                  (i) => TransactionRecord(
                    id: '$i',
                    sale: i.isEven,
                    total: 125000,
                    createdAt: DateTime(2026, 12, 16, 10, i),
                    lines: const [],
                  ),
                ),
              ),
            ],
            child: LedgerLanguage(
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? AppTheme.dark : AppTheme.light,
                home: const AppShell(),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('+125,000'), findsWidgets);
        for (final i in [1, 3, 4, 0, 2]) {
          await t.tap(find.byType(NavigationDestination).at(i));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
        expect(find.byType(SaleCartSheet), findsOneWidget);
        await t.tap(find.byIcon(Icons.close_rounded).first);
        await t.pumpAndSettle();
        expect(find.text('+125,000'), findsWidgets);
      },
    );
  }
}
