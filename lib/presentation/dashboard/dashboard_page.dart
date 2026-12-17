import 'package:sai_mate/core/ledger_language.dart';
import 'package:sai_mate/presentation/widgets/ledger_art.dart';

import 'daybook.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sai_mate/core/app_style.dart';
import 'package:sai_mate/core/entry_type.dart';
import 'package:sai_mate/presentation/account/account_sheet.dart';
import 'package:sai_mate/presentation/widgets/shop_widgets.dart';
import 'package:sai_mate/presentation/catalog/product_widgets.dart';
import 'package:sai_mate/presentation/catalog/catalog_pages.dart';
import 'package:sai_mate/presentation/entry/entry_sheet.dart';
import 'package:sai_mate/domain/shop_models.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/advanced_reports_page.dart';
import 'package:sai_mate/presentation/dashboard_insights.dart';
import 'package:sai_mate/presentation/press_feedback.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(transactionHistoryProvider);
    final records = history.valueOrNull ?? const <TransactionRecord>[];
    final products = ref.watch(productsProvider);
    final customers = ref.watch(customersProvider);
    final shop = ref.watch(shopProvider).valueOrNull;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: DashboardHeader(
              shopName: shop?.shopName ?? 'Sai Mate',
              ownerName: shop?.ownerName ?? '',
              online: ref.watch(isOnlineProvider),
              onAccountTap: () => showAccountSheet(
                context,
                ref,
                shopName: shop?.shopName ?? 'Sai Mate',
                ownerName: shop?.ownerName ?? '',
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            sliver: SliverList.list(
              children: [
                TextField(
                  onSubmitted: (value) {
                    ref.read(searchProvider.notifier).state = value;
                    ref.read(tabProvider.notifier).state = 1;
                  },
                  decoration: InputDecoration(
                    hintText: context.tr(
                      'ပစ္စည်းရှာရန်...',
                      'Search products…',
                    ),
                    prefixIcon: Icon(Icons.search_rounded),
                    suffixIcon: Icon(Icons.arrow_forward_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                SectionTitle(
                  context.tr('အရောင်း သုံးသပ်ချက်', 'Sales overview'),
                ),
                const SizedBox(height: 6),
                if (records.isNotEmpty) DaybookRows(records),
                DashboardMetric(
                  featured: true,
                  title: context.tr('လတ်တလော အရောင်း', 'Recent sales'),
                  subtitle: context.tr(
                    'နောက်ဆုံး ၁၀၀ ခုအထိ',
                    'Up to 100 latest records',
                  ),
                  value: records
                      .where((r) => r.sale)
                      .fold<int>(0, (sum, r) => sum + r.total),
                  color: accent,
                  icon: Icons.bar_chart_rounded,
                ),
                const DoubleRule(),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DashboardMetric(
                        title: context.tr('အဝယ်', 'Purchases'),
                        subtitle: context.tr('လတ်တလော', 'Recent'),
                        value: records
                            .where((r) => !r.sale)
                            .fold<int>(0, (sum, r) => sum + r.total),
                        color: coral,
                        icon: Icons.shopping_bag_outlined,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: DashboardMetric(
                        title: context.tr('ပစ္စည်းတန်ဖိုး', 'Stock value'),
                        subtitle: context.tr('ဝယ်ဈေးဖြင့်', 'At cost'),
                        value: products.fold<int>(
                          0,
                          (sum, p) => sum + p.stock * p.costPrice,
                        ),
                        color: accent,
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: DashboardMetric(
                        title: context.tr('ရရန်ရှိငွေ', 'Receivable'),
                        subtitle: context.tr('အကြွေးကျန်', 'Outstanding'),
                        value: shop?.outstandingDebt ?? 0,
                        color: orange,
                        icon: Icons.hourglass_bottom_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SectionTitle(context.tr('အမြန်လုပ်ဆောင်ရန်', 'Quick actions')),
                const SizedBox(height: 8),
                Row(
                  children: [
                    QuickAction(
                      EntryType.sale,
                      Icons.add,
                      context.tr('ရောင်းမည်', 'Sell'),
                    ),
                    QuickAction(
                      EntryType.purchase,
                      Icons.south_west,
                      context.tr('ဝယ်မည်', 'Purchase'),
                    ),
                    QuickAction(
                      EntryType.customer,
                      Icons.person_outline,
                      context.tr('ဖောက်သည်', 'Customer'),
                    ),
                    QuickAction(
                      EntryType.debt,
                      Icons.history,
                      context.tr('အကြွေး', 'Debt'),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                history.when(
                  data: (data) => DashboardInsights(records: data),
                  loading: () => const SizedBox(
                    height: 220,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, _) => TextButton.icon(
                    onPressed: withLightImpact(
                      () => ref.invalidate(transactionHistoryProvider),
                    ),
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      context.tr('အရောင်းစာရင်း ပြန်ဖွင့်ရန်', 'Retry sales'),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SectionTitle(
                  context.tr('ပစ္စည်းလက်ကျန်', 'Inventory'),
                  action: context.tr('အားလုံးကြည့်ရန် ›', 'View all ›'),
                  onTap: withLightImpact(
                    () => ref.read(tabProvider.notifier).state = 1,
                  ),
                ),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    children: products
                        .take(3)
                        .map((product) => ProductRow(product, divider: true))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 22),
                SectionTitle(
                  context.tr('မကြာသေးခင် အကြွေးများ', 'Recent debts'),
                  action: context.tr('စာရင်း ›', 'View ›'),
                  onTap: withLightImpact(
                    () => ref.read(tabProvider.notifier).state = 2,
                  ),
                ),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    children: customers
                        .take(2)
                        .map((customer) => CustomerRow(customer, divider: true))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.shopName,
    required this.ownerName,
    required this.online,
    required this.onAccountTap,
  });

  final String shopName;
  final String ownerName;
  final bool online;
  final VoidCallback onAccountTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LedgerBrand(
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: online
                    ? context.tr('အင်တာနက် ချိတ်ထားသည်', 'Online')
                    : context.tr('အင်တာနက် မရှိပါ', 'Offline'),
                child: Icon(
                  online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              IconButton(
                onPressed: withLightImpact(onAccountTap),
                tooltip: context.tr('အကောင့်', 'Account'),
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
        ),
        DaybookDate(shop: shopName, owner: ownerName),
      ],
    ),
  );
}

class QuickAction extends StatelessWidget {
  const QuickAction(this.type, this.icon, this.label, {super.key});
  final EntryType type;
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: withLightImpact(() => showEntrySheet(context, type)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: type == EntryType.sale
                ? Theme.of(context).colorScheme.primary
                : appCardColor(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: appLineColor(context)),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: type == EntryType.sale
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(
                  color: type == EntryType.sale
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.primary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
