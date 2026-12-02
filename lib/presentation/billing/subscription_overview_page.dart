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
        title: const Text('Subscription'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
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
                const Text(
                  'Subscription ကို မဖွင့်နိုင်ပါ။ ဝန်ဆောင်မှု ပြင်ဆင်ပြီးကြောင်းနှင့် အင်တာနက်ချိတ်ဆက်မှု စစ်ဆေးပါ။',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: withLightImpact(
                    () => ref.invalidate(subscriptionOverviewProvider),
                  ),
                  child: const Text('ပြန်ကြိုးစားမည်'),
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
            padding: const EdgeInsets.all(20),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              billingPanel(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          color: Colors.black,
                          size: 30,
                        ),
                        const Spacer(),
                        Chip(
                          label: Text(
                            data.active
                                ? 'ACTIVE'
                                : data.subscription == null
                                ? 'NO SUBSCRIPTION'
                                : 'EXPIRED',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      data.subscription?['plan_name'] as String? ??
                          'ဆိုင်အတွက် အစီအစဉ်ရွေးပါ',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.subscription == null
                          ? 'ငွေပေးချေမှု အတည်ပြုပြီးမှ စတင်ပါမည်။'
                          : 'သက်တမ်းကုန်ရက် · ${billingDate(data.subscription!['expires_at'])}',
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ],
                ),
                color: billingAccent,
              ),
              if (data.pending)
                billingPanel(
                  context,
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.hourglass_top_rounded),
                    title: Text('စစ်ဆေးနေပါသည်'),
                    subtitle: Text(
                      'ငွေလွှဲပြေစာ ပို့ပြီးပါပြီ။ ထပ်မံငွေလွှဲရန် မလိုပါ။ Refresh နှိပ်ပြီး အခြေအနေကြည့်နိုင်ပါသည်။',
                    ),
                  ),
                ),
              if (!data.owner)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text('ဆိုင်ပိုင်ရှင်သာ subscription ဝယ်ယူနိုင်ပါသည်။'),
                ),
              if (data.reviewer)
                billingPanel(
                  context,
                  Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.fact_check_outlined),
                        title: const Text('Payment review'),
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
                        title: const Text('Plans & payment accounts'),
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
              const Text(
                'အစီအစဉ်များ',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              if (data.plans.isEmpty || data.methods.isEmpty)
                billingPanel(
                  context,
                  const Text(
                    'အစီအစဉ်နှင့် ငွေလက်ခံအကောင့်များ ပြင်ဆင်နေပါသည်။ ငွေလွှဲခြင်း မပြုသေးပါနှင့်။',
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
                      Text('${plan['duration_days']} ရက်'),
                      const SizedBox(height: 12),
                      Text(
                        billingMoney(plan['price']),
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
                            data.active ? 'သက်တမ်းတိုးမည်' : 'ရွေးချယ်မည်',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'ငွေပေးချေမှု မှတ်တမ်း',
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
                    child: const Text('အားလုံး'),
                  ),
                ],
              ),
              if (data.payments.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('ငွေပေးချေမှု မရှိသေးပါ။'),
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
