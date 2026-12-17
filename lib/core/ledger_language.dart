import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LedgerLanguage extends StatefulWidget {
  const LedgerLanguage({super.key, required this.child});
  final Widget child;
  @override
  State<LedgerLanguage> createState() => _LedgerLanguageState();
}

class _LedgerLanguageState extends State<LedgerLanguage> {
  static const key = 'sai_mate_ui_english';
  bool english = false;
  bool changed = false;
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final saved = (await SharedPreferences.getInstance()).getBool(key);
    if (mounted && !changed && saved == true) setState(() => english = true);
  }

  Future<void> setEnglish(bool value) async {
    changed = true;
    setState(() => english = value);
    await (await SharedPreferences.getInstance()).setBool(key, value);
  }

  @override
  Widget build(BuildContext context) =>
      _LanguageScope(english: english, change: setEnglish, child: widget.child);
}

class _LanguageScope extends InheritedWidget {
  const _LanguageScope({
    required this.english,
    required this.change,
    required super.child,
  });
  final bool english;
  final ValueChanged<bool> change;
  @override
  bool updateShouldNotify(_LanguageScope old) => english != old.english;
}

extension LedgerLabels on BuildContext {
  bool get english =>
      dependOnInheritedWidgetOfExactType<_LanguageScope>()?.english ?? false;
  String get currency => tr('ကျပ်', 'Ks');
  String ledgerDate(DateTime date) =>
      MaterialLocalizations.of(this).formatShortDate(date);
  String tr(String my, String en) => english ? en : my;
}

class LanguageChoice extends StatelessWidget {
  const LanguageChoice({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_LanguageScope>();
    if (scope == null) return const SizedBox.shrink();
    if (compact) {
      return TextButton.icon(
        onPressed: () => scope.change(!scope.english),
        icon: const Icon(Icons.language, size: 19),
        label: Text(scope.english ? 'မြန်မာ' : 'English'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          context.tr('ဘာသာစကား', 'Language'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        for (final en in [false, true])
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            selected: scope.english == en,
            leading: Icon(
              scope.english == en
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
            ),
            title: Text(en ? 'English' : 'မြန်မာ'),
            onTap: () => scope.change(en),
          ),
        const Divider(),
      ],
    );
  }
}
