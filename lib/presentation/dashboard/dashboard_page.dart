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
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 98),
            sliver: SliverList.list(
              children: [
                TextField(
                  onSubmitted: (value) {
                    ref.read(searchProvider.notifier).state = value;
                    ref.read(tabProvider.notifier).state = 1;
                  },
                  decoration: const InputDecoration(
                    hintText: 'ပစ္စည်းရှာရန်...',
                    prefixIcon: Icon(Icons.search_rounded),
                    suffixIcon: Icon(Icons.arrow_forward_rounded),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionTitle('အရောင်း သုံးသပ်ချက်'),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: DashboardMetric(
                        title: 'လတ်တလော အရောင်း',
                        subtitle: 'နောက်ဆုံး ၁၀၀ ခုအထိ',
                        value: records
                            .where((r) => r.sale)
                            .fold<int>(0, (sum, r) => sum + r.total),
                        color: accent,
                        icon: Icons.sell_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 1,
                      child: DashboardMetric(
                        title: 'ရရန်ရှိငွေ',
                        subtitle: 'စုစုပေါင်း အကြွေးကျန်',
                        value: shop?.outstandingDebt ?? 0,
                        color: orange,
                        icon: Icons.hourglass_bottom_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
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
                    label: const Text('အရောင်းစာရင်း ပြန်ဖွင့်ရန်'),
                  ),
                ),
                const SizedBox(height: 26),
                const SectionTitle('အမြန်လုပ်ဆောင်ရန်'),
                const SizedBox(height: 8),
                Row(
                  children: const [
                    QuickAction(EntryType.sale, Icons.add, 'ရောင်းမည်'),
                    QuickAction(EntryType.purchase, Icons.south_west, 'ဝယ်မည်'),
                    QuickAction(
                      EntryType.customer,
                      Icons.person_outline,
                      'ဖောက်သည်',
                    ),
                    QuickAction(EntryType.debt, Icons.history, 'အကြွေး'),
                  ],
                ),
                const SizedBox(height: 22),
                SectionTitle(
                  'ပစ္စည်းလက်ကျန်',
                  action: 'အားလုံးကြည့်ရန် ›',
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
                  'မကြာသေးခင် အကြွေးများ',
                  action: 'စာရင်း ›',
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
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
    child: Row(
      children: [
        IconButton.filledTonal(
          onPressed: withLightImpact(onAccountTap),
          tooltip: 'အကောင့်',
          style: IconButton.styleFrom(
            backgroundColor: appRaisedSurface(context),
            minimumSize: const Size(48, 48),
          ),
          icon: const Icon(Icons.menu_rounded),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              Text(
                ownerName.isEmpty ? 'မင်္ဂလာပါ' : 'မင်္ဂလာပါ၊ $ownerName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                shopName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: online ? 'Online' : 'Offline',
          child: CircleAvatar(
            radius: 24,
            backgroundColor: appRaisedSurface(context),
            child: Icon(
              online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
              color: online
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
            ),
          ),
        ),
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
            color: appRaisedSurface(context),
            borderRadius: BorderRadius.circular(19),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(height: 5),
              Text(label, style: const TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ),
    ),
  );
}
