import '../widgets/ledger_art.dart';

import 'package:sai_mate/core/ledger_language.dart';

import 'billing_providers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/subscription_repository.dart';
import '../press_feedback.dart';

import 'billing_widgets.dart';

class BillingConfigEditor extends ConsumerStatefulWidget {
  const BillingConfigEditor({super.key, required this.plans, this.row});
  final bool plans;
  final BillingRow? row;
  @override
  ConsumerState<BillingConfigEditor> createState() =>
      _BillingConfigEditorState();
}

class _BillingConfigEditorState extends ConsumerState<BillingConfigEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.row?['name'] as String?,
  );
  late final _first = TextEditingController(
    text: widget.row?[widget.plans ? 'price' : 'account_name']?.toString(),
  );
  late final _second = TextEditingController(
    text: widget.row?[widget.plans ? 'duration_days' : 'account_number']
        ?.toString(),
  );
  late final _details = TextEditingController(
    text: widget.row?[widget.plans ? 'description' : 'instructions'] as String?,
  );
  late bool _active = widget.row?['active'] as bool? ?? true;
  bool _busy = false;
  String? _failure;
  @override
  void dispose() {
    _name.dispose();
    _first.dispose();
    _second.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(subscriptionRepositoryProvider).saveConfig(widget.plans, {
        if (widget.row != null) 'id': widget.row!['id'],
        'name': _name.text.trim(),
        'active': _active,
        if (widget.plans) ...{
          'price': int.parse(_first.text.trim()),
          'duration_days': int.parse(_second.text.trim()),
          'description': _details.text.trim(),
        } else ...{
          'account_name': _first.text.trim(),
          'account_number': _second.text.trim(),
          'instructions': _details.text.trim(),
        },
      });
      ref.invalidate(subscriptionOverviewProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _failure = billingError(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
    int max = 120,
    int? limit,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      enabled: !_busy,
      maxLength: max,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        if (v == null || v.trim().isEmpty) {
          return context.tr('ဖြည့်ရန် လိုအပ်ပါသည်', 'Required');
        }
        if (number &&
            (int.tryParse(v.trim()) == null ||
                int.parse(v.trim()) < 1 ||
                int.parse(v.trim()) > (limit ?? 2147483647))) {
          return context.tr('မှန်ကန်သော ပမာဏထည့်ပါ', 'Enter a valid amount');
        }
        return null;
      },
    ),
  );
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        bottom: const LedgerBarRule(),
        title: Text(
          widget.plans
              ? context.tr('အသင်းဝင်အစီအစဉ်', 'Subscription plan')
              : context.tr('ငွေလက်ခံအကောင့်', 'Payment account'),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_name, context.tr('အမည်', 'Name'), max: 80),
            _field(
              _first,
              widget.plans
                  ? context.tr('ဈေးနှုန်း (ကျပ်)', 'Price (MMK)')
                  : context.tr('အကောင့်အမည်', 'Account holder name'),
              number: widget.plans,
            ),
            _field(
              _second,
              widget.plans
                  ? context.tr('သက်တမ်း (ရက်)', 'Duration (days)')
                  : context.tr('အကောင့်နံပါတ်', 'Account number'),
              number: widget.plans,
              limit: widget.plans ? 1095 : null,
            ),
            TextField(
              controller: _details,
              enabled: !_busy,
              maxLength: 1000,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: widget.plans
                    ? context.tr(
                        'အသေးစိတ်အချက်အလက်',
                        'Description / included features',
                      )
                    : context.tr(
                        'ငွေလွှဲရန် ညွှန်ကြားချက်',
                        'Payment instructions',
                      ),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                context.tr('အသုံးပြုခွင့်ပြုမည်', 'Available to customers'),
              ),
              value: _active,
              onChanged: _busy
                  ? null
                  : withSelectionImpact(
                      (bool v) => setState(() => _active = v),
                    ),
            ),
            if (_failure != null) Text(_failure!),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : withLightImpact(_save),
              child: Text(
                _busy
                    ? context.tr('သိမ်းနေပါသည်…', 'Saving…')
                    : context.tr('သိမ်းမည်', 'Save'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
