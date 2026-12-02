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
    builder: (sheetContext) => SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.storefront_rounded, color: accent, size: 42),
            const SizedBox(height: 10),
            Text(
              shopName,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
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
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.workspace_premium_rounded),
              title: const Text('Subscription'),
              subtitle: const Text('အစီအစဉ် · ငွေလွှဲပြေစာ · သက်တမ်း'),
              trailing: const Icon(Icons.chevron_right),
              onTap: withLightImpact(() {
                Navigator.pop(sheetContext);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SubscriptionPage(),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Consumer(
              builder: (context, ref, child) {
                ref.watch(themeModeProvider);
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return SwitchListTile.adaptive(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  secondary: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: accent,
                  ),
                  title: const Text('အမှောင်ပုံစံ'),
                  subtitle: Text(isDark ? 'Dark mode' : 'Light mode'),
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
                    title: const Text('အကောင့်မှ ထွက်မည်လား'),
                    content: const Text(
                      'နောက်တစ်ကြိမ် အသုံးပြုရန် အီးမေးလ်နှင့် စကားဝှက်ဖြင့် ပြန်ဝင်ရပါမည်။',
                    ),
                    actions: [
                      TextButton(
                        onPressed: withLightImpact(
                          () => Navigator.pop(dialogContext, false),
                        ),
                        child: const Text('မထွက်သေးပါ'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: red),
                        onPressed: withLightImpact(
                          () => Navigator.pop(dialogContext, true),
                        ),
                        child: const Text('ထွက်မည်'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true && sheetContext.mounted) {
                  Navigator.pop(sheetContext, true);
                }
              }),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('အကောင့်မှ ထွက်မည်'),
            ),
          ],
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
        SnackBar(content: Text('အကောင့်မှ ထွက်၍မရပါ။ ${error.message}')),
      );
    }
  }
}
