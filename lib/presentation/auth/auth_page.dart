import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sai_mate/core/app_style.dart';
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
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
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
      body: SafeArea(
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
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: accent,
                          child: Icon(
                            Icons.storefront_rounded,
                            color: ink,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'ဆိုင်မိတ်',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Light / Dark',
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
                    const SizedBox(height: 40),
                    Text(
                      register ? 'ဆိုင်အသစ် ဖွင့်မည်' : 'ပြန်လည်ကြိုဆိုပါတယ်',
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      register
                          ? 'သင့်ဆိုင်ကို တစ်နေရာတည်းမှ စီမံပါ။'
                          : 'သင့်ဆိုင်အကောင့်သို့ ဝင်ရောက်ပါ။',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: appRaisedSurface(context),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (register) ...[
                            FormFieldBox(controller: name, label: 'အမည်'),
                            FormFieldBox(controller: shop, label: 'ဆိုင်အမည်'),
                          ],
                          const SizedBox(height: 12),
                          TextField(
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'အီးမေးလ်',
                              prefixIcon: Icon(Icons.alternate_email_rounded),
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
                              labelText: 'စကားဝှက်',
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                              ),
                              suffixIcon: IconButton(
                                tooltip: _hidePassword
                                    ? 'Show password'
                                    : 'Hide password',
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
                                : Text(register ? 'အကောင့်ဖွင့်မည်' : 'ဝင်မည်'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextButton(
                      onPressed: withLightImpact(
                        _busy
                            ? null
                            : () => ref.read(registerProvider.notifier).state =
                                  !register,
                      ),
                      child: Text(
                        register ? 'အကောင့်ရှိပြီးသား' : 'အကောင့်အသစ်ဖွင့်မည်',
                      ),
                    ),
                  ],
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
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppErrorMessage.from(error))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
