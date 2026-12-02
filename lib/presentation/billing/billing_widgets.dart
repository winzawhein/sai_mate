import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/subscription_repository.dart';
import '../press_feedback.dart';

const billingAccent = Color(0xFFA5EF55);
String billingMoney(dynamic value) =>
    '${NumberFormat('#,##0').format(value)} Ks';
String billingDate(dynamic value) =>
    DateFormat('dd MMM yyyy').format(DateTime.parse(value as String).toLocal());
String billingError(Object e) {
  if (e is FormatException) return e.message;
  if (e is PostgrestException) {
    if (e.code == '23505') {
      return 'ဤငွေလွှဲနံပါတ်ကို တင်ပြီးပါပြီ။ မှတ်တမ်းကို စစ်ဆေးပါ။';
    }
    if (e.code == 'P0001') return e.message;
  }
  return 'မအောင်မြင်ပါ။ အင်တာနက်ချိတ်ဆက်မှု စစ်ပြီး ပြန်ကြိုးစားပါ။';
}

void billingNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
Widget billingPanel(BuildContext context, Widget child, {Color? color}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: color ?? Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(20),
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
            '${billingDate(payment['created_at'])} · ${payment['method_name']}',
          ),
          trailing: Text(billingMoney(payment['amount'])),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            Chip(
              label: Text(switch (payment['status']) {
                'approved' => 'အတည်ပြုပြီး',
                'rejected' => 'ပယ်ချထားသည်',
                _ => 'စစ်ဆေးနေပါသည်',
              }),
            ),
            Text('Ref: ${payment['transaction_reference']}'),
          ],
        ),
        if (payment['review_note'] != null)
          Text(payment['review_note'] as String),
        if (payment['status'] == 'rejected')
          const Text('ပြေစာနှင့် အချက်အလက်စစ်ပြီး အသစ်ပြန်တင်နိုင်ပါသည်။'),
        if (onTap != null) const Text('စစ်ဆေးရန် နှိပ်ပါ →'),
      ],
    ),
  );
}
