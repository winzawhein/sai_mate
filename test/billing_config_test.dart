import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sai_mate/data/subscription_repository.dart';
import 'package:sai_mate/presentation/billing/billing_config_page.dart';
import 'package:sai_mate/presentation/billing/billing_providers.dart';

const planRows = <BillingRow>[
  {
    'id': 'p',
    'name': 'Monthly',
    'price': 7000,
    'duration_days': 30,
    'active': true,
  },
];
const accountRows = <BillingRow>[
  {
    'id': 'a',
    'name': 'KBZPay',
    'account_name': 'Test owner',
    'account_number': '0912345',
    'active': true,
  },
];
void main() {
  testWidgets(
    'tabs keep equal stable dimensions and never render stale row types',
    (tester) async {
      final plans = Completer<List<BillingRow>>();
      final accounts = Completer<List<BillingRow>>();
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            billingConfigProvider.overrideWith(
              (ref, tab) => tab == BillingConfigTab.plans
                  ? plans.future
                  : accounts.future,
            ),
          ],
          child: const MaterialApp(home: BillingConfigPage()),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      plans.complete(planRows);
      await tester.pumpAndSettle();
      expect(find.text('Monthly'), findsOneWidget);
      final planTab = find.byKey(const ValueKey(BillingConfigTab.plans));
      final accountTab = find.byKey(
        const ValueKey(BillingConfigTab.paymentAccounts),
      );
      final originalPlans = tester.getRect(planTab);
      final originalAccounts = tester.getRect(accountTab);
      expect(originalPlans.width, originalAccounts.width);
      expect(originalPlans.height, originalAccounts.height);
      await tester.tap(accountTab);
      await tester.pump();
      expect(find.text('Monthly'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.getRect(planTab), originalPlans);
      expect(tester.getRect(accountTab), originalAccounts);
      accounts.complete(accountRows);
      await tester.pumpAndSettle();
      expect(find.text('KBZPay'), findsOneWidget);
      await tester.tap(planTab);
      await tester.pumpAndSettle();
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('KBZPay'), findsNothing);
      expect(tester.getRect(planTab), originalPlans);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('late plan response cannot replace payment account state', (
    tester,
  ) async {
    final plans = Completer<List<BillingRow>>();
    final accounts = Completer<List<BillingRow>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          billingConfigProvider.overrideWith(
            (ref, tab) =>
                tab == BillingConfigTab.plans ? plans.future : accounts.future,
          ),
        ],
        child: const MaterialApp(home: BillingConfigPage()),
      ),
    );
    await tester.tap(
      find.byKey(const ValueKey(BillingConfigTab.paymentAccounts)),
    );
    await tester.pump();
    accounts.complete(accountRows);
    await tester.pumpAndSettle();
    plans.complete(planRows);
    await tester.pumpAndSettle();
    expect(find.text('KBZPay'), findsOneWidget);
    expect(find.text('Monthly'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('configuration failure supports retry and empty state', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          billingConfigProvider.overrideWith((ref, tab) async {
            if (++attempts == 1) throw Exception('Offline');
            return [];
          }),
        ],
        child: const MaterialApp(home: BillingConfigPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ပြန်ကြိုးစားမည်'));
    await tester.pumpAndSettle();
    expect(find.text('အစီအစဉ် မရှိသေးပါ'), findsOneWidget);
    expect(attempts, 2);
    expect(tester.takeException(), isNull);
  });
}
