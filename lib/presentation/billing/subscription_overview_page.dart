import '../widgets/ledger_art.dart';

import 'package:sai_mate/core/ledger_language.dart';

import 'billing_providers.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../press_feedback.dart';

import 'billing_widgets.dart';
import 'subscription_checkout.dart';
import 'billing_history_page.dart';
import 'billing_config_page.dart';

class SubscriptionPage extends ConsumerWidget {
  const SubscriptionPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(subscriptionOverviewProvider);
    return Scaffold(
      appBar: AppBar(
        bottom: const LedgerBarRule(),
        title: Text(context.tr('အသင်းဝင်အစီအစဉ်', 'Subscription')),
        actions: [
          IconButton(
            tooltip: context.tr('ပြန်လည်ရယူရန်', 'Refresh'),
            onPressed: withLightImpact(
              () => ref.invalidate(subscriptionOverviewProvider),
            ),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 48),
                const SizedBox(height: 16),
                Text(
                  context.tr(
                    'အသင်းဝင်စာမျက်နှာကို မဖွင့်နိုင်ပါ။ ဝန်ဆောင်မှု ပြင်ဆင်ပြီးကြောင်းနှင့် အင်တာနက်ချိတ်ဆက်မှု စစ်ဆေးပါ။',
                    'Cannot open subscriptions. Check your connection and service setup.',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: withLightImpact(
                    () => ref.invalidate(subscriptionOverviewProvider),
                  ),
                  child: Text(context.tr('ပြန်ကြိုးစားမည်', 'Retry')),
                ),
              ],
            ),
          ),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(subscriptionOverviewProvider);
            await ref.read(subscriptionOverviewProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.all(12),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              billingPanel(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.workspace_premium_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 30,
                        ),
                        const Spacer(),
                        Chip(
                          label: Text(
                            data.active
                                ? context.tr('သက်တမ်းရှိသည်', 'ACTIVE')
                                : data.subscription == null
                                ? context.tr(
                                    'အသင်းမဝင်ရသေးပါ',
                                    'NO SUBSCRIPTION',
                                  )
                                : context.tr('သက်တမ်းကုန်ပြီ', 'EXPIRED'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      data.subscription?['plan_name'] as String? ??
                          context.tr(
                            'ဆိုင်အတွက် အစီအစဉ်ရွေးပါ',
                            'Choose a shop plan',
                          ),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.subscription == null
                          ? context.tr(
                              'ငွေပေးချေမှု အတည်ပြုပြီးမှ စတင်ပါမည်။',
                              'Starts after payment approval.',
                            )
                          : '${context.tr('သက်တမ်းကုန်ရက်', 'Expires')} · ${billingDate(context, data.subscription!['expires_at'])}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (data.pending)
                billingPanel(
                  context,
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.hourglass_top_rounded),
                    title: Text(context.tr('စစ်ဆေးနေပါသည်', 'Pending review')),
                    subtitle: Text(
                      context.tr(
                        'ငွေလွှဲပြေစာ ပို့ပြီးပါပြီ။ ထပ်မံငွေလွှဲရန် မလိုပါ။ ပြန်လည်ရယူရန် နှိပ်ပြီး အခြေအနေကြည့်နိုင်ပါသည်။',
                        'Slip sent. No further payment is needed. Refresh to check progress.',
                      ),
                    ),
                  ),
                ),
              if (!data.owner)
                Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    context.tr(
                      'ဆိုင်ပိုင်ရှင်သာ အသင်းဝင်အစီအစဉ် ဝယ်ယူနိုင်ပါသည်။',
                      'Only shop owners can subscribe.',
                    ),
                  ),
                ),
              if (data.reviewer)
                billingPanel(
                  context,
                  Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.fact_check_outlined),
                        title: Text(
                          context.tr(
                            'ငွေပေးချေမှု စစ်ဆေးရန်',
                            'Payment review',
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: withLightImpact(
                          () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const BillingReviewPage(),
                            ),
                          ),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.tune),
                        title: Text(
                          context.tr(
                            'အစီအစဉ်နှင့် ငွေလက်ခံအကောင့်',
                            'Plans & payment accounts',
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: withLightImpact(
                          () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const BillingConfigPage(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                context.tr('အစီအစဉ်များ', 'Plans'),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              if (data.plans.isEmpty || data.methods.isEmpty)
                billingPanel(
                  context,
                  Text(
                    context.tr(
                      'အစီအစဉ်နှင့် ငွေလက်ခံအကောင့်များ ပြင်ဆင်နေပါသည်။ ငွေလွှဲခြင်း မပြုသေးပါနှင့်။',
                      'Plans and payment accounts are being set up. Please wait before transferring funds.',
                    ),
                  ),
                ),
              for (final plan in data.plans)
                billingPanel(
                  context,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan['name'] as String,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${plan['duration_days']} ${context.tr('ရက်', 'days')}',
                      ),
                      const SizedBox(height: 12),
                      Text(
                        billingMoney(context, plan['price']),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if ((plan['description'] as String).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(plan['description'] as String),
                        ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed:
                              !data.owner ||
                                  data.pending ||
                                  data.methods.isEmpty
                              ? null
                              : withLightImpact(() async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => SubscriptionCheckout(
                                        data: data,
                                        plan: plan,
                                      ),
                                    ),
                                  );
                                  ref.invalidate(subscriptionOverviewProvider);
                                }),
                          child: Text(
                            data.active
                                ? context.tr('သက်တမ်းတိုးမည်', 'Renew')
                                : context.tr('ရွေးချယ်မည်', 'Select'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('ငွေပေးချေမှု မှတ်တမ်း', 'Payment history'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: withLightImpact(
                      () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BillingHistoryPage(shopId: data.shopId),
                        ),
                      ),
                    ),
                    child: Text(context.tr('အားလုံး', 'All')),
                  ),
                ],
              ),
              if (data.payments.isEmpty)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    context.tr('ငွေပေးချေမှု မရှိသေးပါ။', 'No payments yet.'),
                  ),
                ),
              for (final payment in data.payments.take(5))
                PaymentCard(payment: payment),
            ],
          ),
        ),
      ),
    );
  }
}
