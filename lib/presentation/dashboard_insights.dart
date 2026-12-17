import 'package:sai_mate/core/ledger_language.dart';

import '../core/app_style.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../domain/shop_models.dart';

const _lime = Color(0xffb51d19);
const _yellow = Color(0xffd39b3c);

String _money(BuildContext context, int amount) =>
    '${NumberFormat('#,##0').format(amount)} ${context.currency}';

class DashboardMetric extends StatelessWidget {
  const DashboardMetric({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.icon,
    this.featured = false,
  });
  final String title, subtitle;
  final int value;
  final Color color;
  final IconData icon;
  final bool featured;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(vertical: 10, horizontal: featured ? 0 : 6),
    decoration: featured ? null : shopPanel(context, radius: 9),
    child: featured
        ? Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(subtitle, style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _money(context, value),
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          )
        : Column(
            children: [
              Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 18,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _money(context, value),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
  );
}

class DashboardInsights extends StatelessWidget {
  const DashboardInsights({super.key, required this.records});
  final List<TransactionRecord> records;
  @override
  Widget build(BuildContext context) {
    final sales = records.where((r) => r.sale).toList();
    // Unknown methods remain explicit rather than being represented as cash.
    final amounts = <String, int>{
      'Cash': 0,
      'Mobile Pay': 0,
      'Credit / Other': 0,
    };
    final units = <String, int>{};
    final names = <String, String>{};
    for (final sale in sales) {
      final paid = (sale.paid ?? 0).clamp(0, sale.total);
      final key = sale.paymentMethod == 'cash'
          ? 'Cash'
          : sale.paymentMethod == 'mobile'
          ? 'Mobile Pay'
          : 'Credit / Other';
      amounts[key] = amounts[key]! + paid;
      amounts['Credit / Other'] =
          amounts['Credit / Other']! + sale.total - paid;
      for (final line in sale.lines) {
        units.update(
          line.productId,
          (value) => value + line.quantity,
          ifAbsent: () => line.quantity,
        );
        names[line.productId] = line.name;
      }
    }
    final total = amounts.values.fold<int>(0, (sum, value) => sum + value);
    final ranked = units.keys.toList()
      ..sort((a, b) => units[b]!.compareTo(units[a]!));
    final best = ranked.isEmpty ? null : ranked.first;
    final colors = [
      Theme.of(context).colorScheme.primary,
      _yellow,
      const Color(0xFF92929A),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('ငွေပေးချေမှု အမျိုးအစား', 'Payment mix'),
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(3, (i) {
            final entry = amounts.entries.elementAt(i);
            final ratio = total == 0 ? 0.0 : entry.value / total;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == 2 ? 0 : 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: shopPanel(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        switch (entry.key) {
                          'Cash' => context.tr('ငွေသား', 'Cash'),
                          'Mobile Pay' => context.tr(
                            'မိုဘိုင်းငွေချေ',
                            'Mobile Pay',
                          ),
                          _ => context.tr('အကြွေး / အခြား', 'Credit / Other'),
                        },
                        maxLines: 2,
                        style: const TextStyle(fontSize: 10),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${(ratio * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: ratio,
                          color: colors[i],
                          backgroundColor: Colors.grey.withValues(alpha: .25),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            border: Border.all(color: _yellow.withValues(alpha: .45)),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('အရောင်းအများဆုံး ပစ္စည်း', 'Best seller'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      best == null
                          ? context.tr('အရောင်း မရှိသေးပါ', 'No sales yet')
                          : names[best]!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '${best == null ? 0 : units[best]} ${context.tr('ခု', 'units')}',
                  style: const TextStyle(color: _lime, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
