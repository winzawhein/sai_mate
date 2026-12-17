import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sai_mate/app.dart';
import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/core/ledger_language.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/billing/billing_config_page.dart';
import 'package:sai_mate/presentation/billing/billing_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Server and local errors only use the selected language', () {
    for (final error in [
      const AuthException('Invalid login credentials'),
      const PostgrestException(
        message: 'Reviewer access required',
        code: 'P0001',
      ),
      const PostgrestException(
        message: 'A payment is already awaiting review',
        code: 'P0001',
      ),
      const FormatException('ပစ္စည်းအမည် ထည့်ပါ'),
      StateError('လက်ကျန်ပမာဏ မလုံလောက်ပါ'),
      Exception('private server details'),
    ]) {
      final my = AppErrorMessage.from(error, english: false);
      final en = AppErrorMessage.from(error, english: true);
      expect(my, isNot(matches(RegExp('[A-Za-z]'))));
      expect(en, isNot(matches(RegExp('[က-၏]'))));
      expect(en, isNot(contains('private')));
    }
  });
  testWidgets(
    'App language changes native controls and admin screens together',
    (t) async {
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(
              (ref) => Stream.value(
                const AuthState(AuthChangeEvent.initialSession, null),
              ),
            ),
            billingConfigProvider.overrideWith((ref, tab) async => []),
          ],
          child: const SaiMateApp(),
        ),
      );
      await t.pumpAndSettle();
      for (final en in [false, true]) {
        if (en) {
          await t.tap(find.text('English'));
          await t.pumpAndSettle();
        }
        final context = t.element(find.byType(Scaffold).first);
        expect(Localizations.localeOf(context).languageCode, en ? 'en' : 'my');
        expect(context.currency, en ? 'Ks' : 'ကျပ်');
        expect(
          MaterialLocalizations.of(context).cancelButtonLabel.toLowerCase() ==
              'cancel',
          en,
        );
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const BillingConfigPage()),
        );
        await t.pumpAndSettle();
        expect(
          find.text(en ? 'No plans yet' : 'အစီအစဉ် မရှိသေးပါ'),
          findsOneWidget,
        );
        await t.tap(find.byType(BackButton));
        await t.pumpAndSettle();
      }
    },
  );
}
