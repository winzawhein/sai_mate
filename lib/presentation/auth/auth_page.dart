import 'package:sai_mate/presentation/widgets/ledger_art.dart';
import 'package:sai_mate/core/ledger_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/presentation/shell/app_shell.dart';
import 'package:sai_mate/presentation/entry/entry_sheet.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/theme_controller.dart';
import 'package:sai_mate/presentation/press_feedback.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return auth.when(
      data: (value) =>
          value.session == null ? const LoginPage() : const AppShell(),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        body: Center(
          child: Text(AppErrorMessage.from(e, english: context.english)),
        ),
      ),
    );
  }
}

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController(),
      shop = TextEditingController();
  final registerProvider = StateProvider.autoDispose<bool>((ref) => false);
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    shop.dispose();
    super.dispose();
  }

  bool _busy = false;
  bool _hidePassword = true;

  @override
  Widget build(BuildContext context) {
    final register = ref.watch(registerProvider);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(color: colors.surface),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const LanguageChoice(compact: true),
                          IconButton(
                            tooltip: context.tr(
                              'အလင်း / အမှောင်',
                              'Light / Dark',
                            ),
                            onPressed: withLightImpact(
                              () => ref
                                  .read(themeModeProvider.notifier)
                                  .setDark(
                                    Theme.of(context).brightness !=
                                        Brightness.dark,
                                  ),
                            ),
                            icon: Icon(
                              Theme.of(context).brightness == Brightness.dark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                            ),
                          ),
                        ],
                      ),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned(
                            right: 0,
                            top: 0,
                            child: Blossom(width: 104),
                          ),
                          Column(
                            children: [
                              LedgerSeal(size: register ? 48 : 78),
                              const SizedBox(height: 16),
                              const Text(
                                'Sai Mate',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        register
                            ? context.tr('ဆိုင်အသစ် ဖွင့်မည်', 'Open a shop')
                            : context.tr(
                                'သင့်ဆိုင်အကောင့်သို့ ဝင်ရောက်ပါ။',
                                'Sign in to your shop',
                              ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (register) ...[
                              FormFieldBox(
                                controller: name,
                                label: context.tr('အမည်', 'Name'),
                              ),
                              FormFieldBox(
                                controller: shop,
                                label: context.tr('ဆိုင်အမည်', 'Shop name'),
                              ),
                            ],
                            const SizedBox(height: 12),
                            TextField(
                              controller: email,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: context.tr('အီးမေးလ်', 'Email'),
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: password,
                              obscureText: _hidePassword,
                              autofillHints: [
                                register
                                    ? AutofillHints.newPassword
                                    : AutofillHints.password,
                              ],
                              onSubmitted: (_) {
                                if (!_busy) _submit(register);
                              },
                              decoration: InputDecoration(
                                labelText: context.tr('စကားဝှက်', 'Password'),
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _hidePassword
                                      ? context.tr(
                                          'စကားဝှက် ပြရန်',
                                          'Show password',
                                        )
                                      : context.tr(
                                          'စကားဝှက် ဖျောက်ရန်',
                                          'Hide password',
                                        ),
                                  onPressed: withLightImpact(
                                    () => setState(
                                      () => _hidePassword = !_hidePassword,
                                    ),
                                  ),
                                  icon: Icon(
                                    _hidePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),
                            FilledButton(
                              onPressed: withLightImpact(
                                _busy ? null : () => _submit(register),
                              ),
                              child: _busy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      register
                                          ? context.tr(
                                              'အကောင့်ဖွင့်မည်',
                                              'Create account',
                                            )
                                          : context.tr('ဝင်မည်', 'Sign in'),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextButton(
                        onPressed: withLightImpact(
                          _busy
                              ? null
                              : () =>
                                    ref.read(registerProvider.notifier).state =
                                        !register,
                        ),
                        child: Text(
                          register
                              ? context.tr(
                                  'အကောင့်ရှိပြီးသား',
                                  'Already registered? Sign in',
                                )
                              : context.tr(
                                  'အကောင့်အသစ်ဖွင့်မည်',
                                  'Create account',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(bool register) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (register) {
        await Supabase.instance.client.auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {'full_name': name.text.trim(), 'shop_name': shop.text.trim()},
        );
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
      ref.invalidate(shopProvider);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorMessage.from(error, english: context.english),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
