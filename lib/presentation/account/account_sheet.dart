import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/presentation/widgets/ledger_art.dart';
import 'package:sai_mate/core/ledger_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sai_mate/core/app_style.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/theme_controller.dart';
import 'package:sai_mate/presentation/press_feedback.dart';
import 'package:sai_mate/presentation/subscription_page.dart';

Future<void> showAccountSheet(
  BuildContext context,
  WidgetRef ref, {
  required String shopName,
  required String ownerName,
}) async {
  final user = Supabase.instance.client.auth.currentUser;
  final shouldLogout = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .9,
    ),
    builder: (sheetContext) => Builder(
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: LedgerSeal(size: 48)),
              const SizedBox(height: 10),
              Text(
                shopName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (ownerName.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(ownerName, textAlign: TextAlign.center),
              ],
              if (user?.email case final email?) ...[
                const SizedBox(height: 3),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.workspace_premium_rounded),
                title: Text(context.tr('အသင်းဝင်အစီအစဉ်', 'Subscription')),
                subtitle: Text(
                  context.tr(
                    'အစီအစဉ် · ငွေလွှဲပြေစာ · သက်တမ်း',
                    'Plans · Payment slips · Expiry',
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: withLightImpact(() {
                  final navigator = Navigator.of(sheetContext);
                  navigator.pop();
                  navigator.push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SubscriptionPage(),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              const LanguageChoice(),
              Consumer(
                builder: (context, ref, child) {
                  ref.watch(themeModeProvider);
                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  return SwitchListTile.adaptive(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    secondary: Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(context.tr('အမှောင်ပုံစံ', 'Dark mode')),
                    subtitle: Text(
                      isDark
                          ? context.tr('အမှောင်', 'Dark')
                          : context.tr('အလင်း', 'Light'),
                    ),
                    value: isDark,
                    onChanged: withSelectionImpact(
                      ref.read(themeModeProvider.notifier).setDark,
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: red,
                  side: const BorderSide(color: red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: withLightImpact(() async {
                  final confirmed = await showDialog<bool>(
                    context: sheetContext,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(
                        context.tr('အကောင့်မှ ထွက်မည်လား', 'Sign out?'),
                      ),
                      content: Text(
                        context.tr(
                          'နောက်တစ်ကြိမ် အသုံးပြုရန် အီးမေးလ်နှင့် စကားဝှက်ဖြင့် ပြန်ဝင်ရပါမည်။',
                          'Sign in again with your email and password next time.',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: withLightImpact(
                            () => Navigator.pop(dialogContext, false),
                          ),
                          child: Text(context.tr('မထွက်သေးပါ', 'Cancel')),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: red),
                          onPressed: withLightImpact(
                            () => Navigator.pop(dialogContext, true),
                          ),
                          child: Text(context.tr('ထွက်မည်', 'Sign out')),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && sheetContext.mounted) {
                    Navigator.pop(sheetContext, true);
                  }
                }),
                icon: const Icon(Icons.logout_rounded),
                label: Text(context.tr('အကောင့်မှ ထွက်မည်', 'Sign out')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (shouldLogout != true) return;
  try {
    ref.read(tabProvider.notifier).state = 0;
    ref.read(searchProvider.notifier).state = '';
    ref.invalidate(shopProvider);
    await Supabase.instance.client.auth.signOut();
  } on AuthException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${context.tr('အကောင့်မှ ထွက်၍မရပါ။', 'Could not sign out.')} ${AppErrorMessage.from(error, english: context.english)}',
          ),
        ),
      );
    }
  }
}
