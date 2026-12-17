import 'package:sai_mate/core/ledger_language.dart';

import '../../core/app_style.dart';

import '../../core/app_error.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/subscription_repository.dart';
import '../press_feedback.dart';

const billingAccent = Color(0xffb51d19);
String billingMoney(BuildContext context, dynamic value) =>
    '${NumberFormat('#,##0').format(value)} ${context.currency}';
String billingDate(BuildContext context, dynamic value) =>
    context.ledgerDate(DateTime.parse(value as String).toLocal());
String billingError(BuildContext context, Object e) =>
    AppErrorMessage.from(e, english: context.english, billing: true);

void billingNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
Widget billingPanel(BuildContext context, Widget child, {Color? color}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: color ?? Theme.of(context).colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: color == null ? appLineColor(context) : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

class PaymentCard extends StatelessWidget {
  const PaymentCard({super.key, required this.payment, this.onTap});
  final BillingRow payment;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => billingPanel(
    context,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          onTap: withLightImpact(onTap),
          title: Text(
            payment['plan_name'] as String,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${billingDate(context, payment['created_at'])} · ${payment['method_name']}',
          ),
          trailing: Text(billingMoney(context, payment['amount'])),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            Chip(
              label: Text(switch (payment['status']) {
                'approved' => context.tr('အတည်ပြုပြီး', 'Approved'),
                'rejected' => context.tr('ပယ်ချထားသည်', 'Rejected'),
                _ => context.tr('စစ်ဆေးနေပါသည်', 'Pending'),
              }),
            ),
            Text(
              '${context.tr('ငွေလွှဲနံပါတ်', 'Ref')}: ${payment['transaction_reference']}',
            ),
          ],
        ),
        if (payment['review_note'] != null)
          Text(payment['review_note'] as String),
        if (payment['status'] == 'rejected')
          Text(
            context.tr(
              'ပြေစာနှင့် အချက်အလက်စစ်ပြီး အသစ်ပြန်တင်နိုင်ပါသည်။',
              'Check the details and submit again.',
            ),
          ),
        if (onTap != null)
          Text(context.tr('စစ်ဆေးရန် နှိပ်ပါ →', 'Tap to review →')),
      ],
    ),
  );
}
