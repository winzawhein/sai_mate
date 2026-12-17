import '../widgets/ledger_art.dart';

import 'package:sai_mate/core/ledger_language.dart';

import 'billing_providers.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/subscription_repository.dart';
import '../press_feedback.dart';

import 'billing_widgets.dart';

class PaymentReviewDetail extends ConsumerStatefulWidget {
  const PaymentReviewDetail({super.key, required this.payment});
  final BillingRow payment;
  @override
  ConsumerState<PaymentReviewDetail> createState() =>
      _PaymentReviewDetailState();
}

class _PaymentReviewDetailState extends ConsumerState<PaymentReviewDetail> {
  final _note = TextEditingController();
  late Future<Uint8List> _image = ref
      .read(subscriptionRepositoryProvider)
      .slip(widget.payment['slip_path'] as String);
  bool _busy = false;
  String? _failure;
  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _review(bool approve) async {
    if (!approve && _note.text.trim().isEmpty) {
      setState(
        () => _failure = context.tr(
          'ပယ်ချရသည့် အကြောင်းရင်း ထည့်ပါ။',
          'Enter a reason.',
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          approve
              ? context.tr('အတည်ပြုမည်လား', 'Approve payment?')
              : context.tr('ပယ်ချမည်လား', 'Reject payment?'),
        ),
        content: Text(
          approve
              ? context.tr(
                  'ငွေဝင်ကြောင်း စစ်ပြီးပါက အသင်းဝင်သက်တမ်းကို ${widget.payment['duration_days']} ရက် တိုးပါမည်။',
                  'Confirm receipt to extend access by ${widget.payment['duration_days']} days.',
                )
              : context.tr(
                  'အကြောင်းရင်းကို ဆိုင်ပိုင်ရှင် မြင်နိုင်ပါမည်။',
                  'The owner will see this reason.',
                ),
        ),
        actions: [
          TextButton(
            onPressed: withLightImpact(() => Navigator.pop(c, false)),
            child: Text(context.tr('မလုပ်သေးပါ', 'Cancel')),
          ),
          FilledButton(
            onPressed: withLightImpact(() => Navigator.pop(c, true)),
            child: Text(context.tr('ဆက်လုပ်မည်', 'Continue')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(subscriptionRepositoryProvider)
          .review(widget.payment['id'] as String, approve, _note.text.trim());
      ref.invalidate(subscriptionOverviewProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(
          () => _failure =
              '${billingError(context, e)} ${context.tr('လက်ရှိအခြေအနေကို ပြန်လည်ရယူစစ်ဆေးပါ။', 'Refresh to check the current status.')}',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        bottom: const LedgerBarRule(),
        title: Text(context.tr('ငွေပေးချေမှု စစ်ဆေးရန်', 'Review payment')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PaymentCard(payment: widget.payment),
          billingPanel(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('အကောင့်', 'Account')}: ${widget.payment['account_name']}',
                ),
                SelectableText(widget.payment['account_number'] as String),
                Text(
                  '${context.tr('ငွေလွှဲရက်', 'Paid')}: ${billingDate(context, widget.payment['paid_at'])}',
                ),
                SelectableText(
                  '${context.tr('ဆိုင်အမှတ်', 'Shop')}: ${widget.payment['shop_id']}',
                ),
              ],
            ),
          ),
          FutureBuilder<Uint8List>(
            future: _image,
            builder: (context, snap) {
              if (snap.hasError) {
                return TextButton(
                  onPressed: withLightImpact(
                    () => setState(
                      () => _image = ref
                          .read(subscriptionRepositoryProvider)
                          .slip(widget.payment['slip_path'] as String),
                    ),
                  ),
                  child: Text(context.tr('ပြေစာ ပြန်ဖွင့်မည်', 'Reload slip')),
                );
              }
              if (!snap.hasData) {
                return const SizedBox(
                  height: 240,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return SizedBox(
                height: 420,
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: Image.memory(
                    snap.data!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Center(
                      child: Text(
                        context.tr(
                          'ပြေစာပုံ ဖွင့်မရပါ။ အသုံးပြုသူကို ပြန်တင်ခိုင်းပါ။',
                          'Cannot open slip. Ask the owner to upload it again.',
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _note,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            enabled: !_busy,
            decoration: InputDecoration(
              labelText: context.tr(
                'စစ်ဆေးချက် / ပယ်ချရသည့် အကြောင်းရင်း',
                'Review note or rejection reason',
              ),
            ),
          ),
          if (_failure != null)
            Text(
              _failure!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : withLightImpact(() => _review(true)),
            icon: const Icon(Icons.check_circle_outline),
            label: Text(
              _busy
                  ? context.tr('လုပ်ဆောင်နေပါသည်…', 'Processing…')
                  : context.tr(
                      'ငွေဝင်ပြီး · အတည်ပြုမည်',
                      'Payment received · Approve',
                    ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : withLightImpact(() => _review(false)),
            child: Text(
              context.tr('ပယ်ချပြီး အကြောင်းပြန်မည်', 'Reject with note'),
            ),
          ),
        ],
      ),
    ),
  );
}
