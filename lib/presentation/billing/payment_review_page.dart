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
      setState(() => _failure = 'ပယ်ချရသည့် အကြောင်းရင်း ထည့်ပါ။');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(approve ? 'အတည်ပြုမည်လား' : 'ပယ်ချမည်လား'),
        content: Text(
          approve
              ? 'ငွေဝင်ကြောင်း စစ်ပြီးပါက subscription ကို ${widget.payment['duration_days']} ရက် သက်တမ်းတိုးပါမည်။'
              : 'အကြောင်းရင်းကို ဆိုင်ပိုင်ရှင် မြင်နိုင်ပါမည်။',
        ),
        actions: [
          TextButton(
            onPressed: withLightImpact(() => Navigator.pop(c, false)),
            child: const Text('မလုပ်သေးပါ'),
          ),
          FilledButton(
            onPressed: withLightImpact(() => Navigator.pop(c, true)),
            child: const Text('ဆက်လုပ်မည်'),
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
              '${billingError(e)} Refresh ဖြင့် လက်ရှိအခြေအနေကို စစ်ပါ။',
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
      appBar: AppBar(title: const Text('Review payment')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PaymentCard(payment: widget.payment),
          billingPanel(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Account: ${widget.payment['account_name']}'),
                SelectableText(widget.payment['account_number'] as String),
                Text('Paid: ${billingDate(widget.payment['paid_at'])}'),
                SelectableText('Shop: ${widget.payment['shop_id']}'),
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
                  child: const Text('ပြေစာ ပြန်ဖွင့်မည်'),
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
                    errorBuilder: (_, _, _) => const Center(
                      child: Text(
                        'ပြေစာပုံ ဖွင့်မရပါ။ အသုံးပြုသူကို ပြန်တင်ခိုင်းပါ။',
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
            decoration: const InputDecoration(
              labelText: 'Review note / ပယ်ချရသည့် အကြောင်းရင်း',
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
              _busy ? 'လုပ်ဆောင်နေပါသည်…' : 'ငွေဝင်ပြီး · အတည်ပြုမည်',
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : withLightImpact(() => _review(false)),
            child: const Text('ပယ်ချပြီး အကြောင်းပြန်မည်'),
          ),
        ],
      ),
    ),
  );
}
