import '../widgets/ledger_art.dart';

import 'package:sai_mate/core/ledger_language.dart';

import 'billing_providers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/subscription_repository.dart';
import '../press_feedback.dart';

import 'billing_widgets.dart';
import 'payment_review_page.dart';

class BillingHistoryPage extends ConsumerStatefulWidget {
  const BillingHistoryPage({
    super.key,
    required this.shopId,
    this.review = false,
  });
  final String shopId;
  final bool review;
  @override
  ConsumerState<BillingHistoryPage> createState() => _BillingHistoryPageState();
}

class BillingReviewPage extends StatelessWidget {
  const BillingReviewPage({super.key});
  @override
  Widget build(BuildContext context) =>
      const BillingHistoryPage(shopId: '', review: true);
}

class _BillingHistoryPageState extends ConsumerState<BillingHistoryPage> {
  final List<BillingRow> _rows = [];
  bool _busy = false, _more = true;
  String? _failure;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool reset = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
      if (reset) {
        _rows.clear();
        _more = true;
      }
    });
    try {
      final repo = ref.read(subscriptionRepositoryProvider);
      final rows = widget.review
          ? await repo.queue(_rows.length)
          : await repo.history(widget.shopId, _rows.length);
      if (mounted) {
        setState(() {
          _rows.addAll(rows);
          _more = rows.length == 20;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _failure = billingError(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      bottom: const LedgerBarRule(),
      title: Text(
        widget.review
            ? context.tr('ငွေပေးချေမှု စစ်ဆေးရန်', 'Payment review')
            : context.tr('ငွေပေးချေမှု မှတ်တမ်း', 'Payment history'),
      ),
      actions: [
        IconButton(
          onPressed: _busy ? null : withLightImpact(() => _load(reset: true)),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (widget.review)
            Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                context.tr(
                  'ငွေလက်ခံအကောင့်တွင် အမှန်တကယ် ဝင်ရောက်သော ပမာဏနှင့် ငွေလွှဲနံပါတ်ကို ပြေစာနှင့် တိုက်စစ်ပြီးမှ အတည်ပြုပါ။',
                  'Verify the amount and transaction ID against the receiving account before approval.',
                ),
              ),
            ),
          if (_rows.isEmpty && !_busy && _failure == null)
            Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                context.tr('မှတ်တမ်း မရှိပါ။', 'No records.'),
                textAlign: TextAlign.center,
              ),
            ),
          for (final p in _rows)
            PaymentCard(
              payment: p,
              onTap: widget.review
                  ? () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => PaymentReviewDetail(payment: p),
                        ),
                      );
                      if (mounted) _load(reset: true);
                    }
                  : null,
            ),
          if (_failure != null) Text(_failure!),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else if (_more || _failure != null)
            OutlinedButton(
              onPressed: withLightImpact(() => _load()),
              child: Text(
                _failure == null
                    ? context.tr('ထပ်ကြည့်မည်', 'Load more')
                    : context.tr('ပြန်ကြိုးစားမည်', 'Retry'),
              ),
            ),
        ],
      ),
    ),
  );
}
