import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/ledger_language.dart';
import '../../domain/shop_models.dart';
import '../widgets/ledger_art.dart';

class DaybookDate extends StatelessWidget {
  const DaybookDate({super.key, required this.shop, required this.owner});
  final String shop, owner;
  static const months = [
    'ဇန်နဝါရီ',
    'ဖေဖော်ဝါရီ',
    'မတ်',
    'ဧပြီ',
    'မေ',
    'ဇွန်',
    'ဇူလိုင်',
    'ဩဂုတ်',
    'စက်တင်ဘာ',
    'အောက်တိုဘာ',
    'နိုဝင်ဘာ',
    'ဒီဇင်ဘာ',
  ];
  @override
  Widget build(BuildContext context) {
    final date = DateTime.now();
    final c = Theme.of(context).colorScheme;
    final digits = date.day.toString();
    return Column(
      children: [
        Stack(
          alignment: Alignment.centerRight,
          children: [
            const Positioned(right: 0, top: 0, child: Blossom(width: 65)),
            Row(
              children: [
                SizedBox(
                  width: 82,
                  height: 80,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.tr(
                        String.fromCharCodes(
                          digits.codeUnits.map((i) => i + 0x1040 - 48),
                        ),
                        digits,
                      ),
                      style: TextStyle(
                        fontSize: 61,
                        fontWeight: FontWeight.bold,
                        color: c.primary,
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 54,
                  width: 1,
                  color: c.outlineVariant,
                  margin: const EdgeInsets.symmetric(horizontal: 13),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(
                          months[date.month - 1],
                          DateFormat.MMMM('en_US').format(date),
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                      Text(
                        shop,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (owner.isNotEmpty)
                        Text(
                          owner,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: c.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 62),
              ],
            ),
          ],
        ),
        Row(
          children: [
            for (int i = -3; i <= 3; i++)
              Expanded(
                child: Center(
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: i == 0
                        ? BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: c.primary, width: 2),
                          )
                        : null,
                    child: Text(
                      '${DateTime(date.year, date.month, date.day + i).day}',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: i == 0 ? c.primary : c.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const Divider(height: 15),
      ],
    );
  }
}

class DaybookRows extends StatelessWidget {
  const DaybookRows(this.records, {super.key});
  final List<TransactionRecord> records;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final money = NumberFormat('#,##0');
    return Column(
      children: [
        for (final r in records.take(4))
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.outlineVariant, width: .7),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 54,
                  child: Text(
                    DateFormat('HH:mm').format(r.createdAt.toLocal()),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: colors.primary, width: .8),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.sale
                              ? context.tr('အရောင်း', 'Sale')
                              : context.tr('အဝယ်', 'Purchase'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          [
                            DateFormat('dd/MM/yyyy')
                                .format(r.createdAt.toLocal()),
                            if (r.partyName?.isNotEmpty == true) r.partyName!,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${r.sale ? "+" : "−"}${money.format(r.total)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        const DoubleRule(),
      ],
    );
  }
}
