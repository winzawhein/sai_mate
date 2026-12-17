import '../widgets/ledger_art.dart';

import 'package:sai_mate/core/ledger_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/subscription_repository.dart';
import '../press_feedback.dart';
import 'billing_config_editor.dart';
import 'billing_providers.dart';
import 'billing_widgets.dart';

class BillingConfigPage extends ConsumerStatefulWidget {
  const BillingConfigPage({super.key});
  @override
  ConsumerState<BillingConfigPage> createState() => _BillingConfigPageState();
}

class _BillingConfigPageState extends ConsumerState<BillingConfigPage> {
  BillingConfigTab _tab = BillingConfigTab.plans;
  void _reload() => ref.invalidate(billingConfigProvider(_tab));

  Future<void> _edit([BillingRow? row]) async {
    final tab = _tab;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            BillingConfigEditor(plans: tab == BillingConfigTab.plans, row: row),
      ),
    );
    if (mounted) ref.invalidate(billingConfigProvider(tab));
  }

  @override
  Widget build(BuildContext context) {
    final rows = ref.watch(billingConfigProvider(_tab));
    return Scaffold(
      appBar: AppBar(
        bottom: const LedgerBarRule(),
        title: Text(context.tr('ငွေပေးချေမှု ဆက်တင်', 'Billing settings')),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: _tab == BillingConfigTab.plans
            ? context.tr('အစီအစဉ် ထည့်ရန်', 'Add plan')
            : context.tr('ငွေလက်ခံအကောင့် ထည့်ရန်', 'Add payment account'),
        onPressed: withLightImpact(() => _edit()),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: BillingTabs(
              selected: _tab,
              onChanged: (tab) => setState(() => _tab = tab),
            ),
          ),
          Expanded(
            child: rows.when(
              skipLoadingOnRefresh: false,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 36),
                      const SizedBox(height: 12),
                      Text(
                        billingError(context, error),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: withLightImpact(_reload),
                        icon: const Icon(Icons.refresh),
                        label: Text(context.tr('ပြန်ကြိုးစားမည်', 'Retry')),
                      ),
                    ],
                  ),
                ),
              ),
              data: (items) => RefreshIndicator(
                onRefresh: () async {
                  _reload();
                  await ref.read(billingConfigProvider(_tab).future);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        child: Column(
                          children: [
                            Icon(
                              _tab == BillingConfigTab.plans
                                  ? Icons.workspace_premium_outlined
                                  : Icons.account_balance_outlined,
                              size: 40,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _tab == BillingConfigTab.plans
                                  ? context.tr(
                                      'အစီအစဉ် မရှိသေးပါ',
                                      'No plans yet',
                                    )
                                  : context.tr(
                                      'ငွေလက်ခံအကောင့် မရှိသေးပါ',
                                      'No payment accounts yet',
                                    ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.tr(
                                '＋ ကိုနှိပ်ပြီး အချက်အလက်များ ထည့်ပါ။',
                                'Tap + to add a record.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    for (final row in items)
                      billingPanel(
                        context,
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(row['name'] as String),
                          subtitle: Text(
                            _tab == BillingConfigTab.plans
                                ? '${billingMoney(context, row['price'])} · ${row['duration_days']} ${context.tr('ရက်', 'days')}'
                                : '${row['account_name']} · ${row['account_number']}',
                          ),
                          trailing: Icon(
                            row['active'] == true
                                ? Icons.check_circle
                                : Icons.pause_circle_outline,
                          ),
                          onTap: withLightImpact(() => _edit(row)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Equal-width tabs with a stable label layout in both selection states.
class BillingTabs extends StatelessWidget {
  const BillingTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });
  final BillingConfigTab selected;
  final ValueChanged<BillingConfigTab> onChanged;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    borderRadius: BorderRadius.circular(18),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (final tab in BillingConfigTab.values)
              Expanded(
                child: Semantics(
                  selected: selected == tab,
                  button: true,
                  child: Material(
                    color: selected == tab ? billingAccent : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      key: ValueKey(tab),
                      borderRadius: BorderRadius.circular(14),
                      onTap: withLightImpact(() => onChanged(tab)),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          child: Center(
                            child: Text(
                              tab == BillingConfigTab.plans
                                  ? context.tr('အစီအစဉ်', 'Plans')
                                  : context.tr(
                                      'ငွေလက်ခံအကောင့်',
                                      'Payment accounts',
                                    ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: selected == tab
                                    ? Colors.white
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
