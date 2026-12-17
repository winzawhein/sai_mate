import 'package:sai_mate/core/ledger_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sai_mate/core/app_style.dart';
import 'package:sai_mate/core/entry_type.dart';
import 'package:sai_mate/presentation/widgets/shop_widgets.dart';
import 'package:sai_mate/presentation/catalog/product_widgets.dart';
import 'package:sai_mate/presentation/entry/entry_sheet.dart';
import 'package:sai_mate/domain/shop_models.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/record_management_sheet.dart';
import 'package:sai_mate/presentation/inventory_add_sheet.dart';
import 'package:sai_mate/presentation/press_feedback.dart';

class CustomerRow extends StatelessWidget {
  const CustomerRow(this.customer, {super.key, this.divider = false});
  final Customer customer;
  final bool divider;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPress: () => showCustomerManagement(context, customer),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: divider
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: appLineColor(context))),
            )
          : null,
      child: Row(
        children: [
          Icon(
            Icons.person_outline,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  customer.note,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${customer.debt} ${context.currency}',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});
  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  int _filter = 0;
  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchProvider).toLowerCase();
    final items = ref
        .watch(productsProvider)
        .where((p) => p.name.toLowerCase().contains(query))
        .where(
          (p) => switch (_filter) {
            1 => p.stock > 0 && p.stock <= p.lowStockLimit,
            2 => p.stock <= 0,
            _ => true,
          },
        )
        .toList();
    return ListPage(
      title: context.tr('ပစ္စည်းလက်ကျန်', 'Inventory'),
      filters: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: 0, label: Text(context.tr('အားလုံး', 'All'))),
          ButtonSegment(
            value: 1,
            label: Text(context.tr('နည်းနေပြီ', 'Low stock')),
          ),
          ButtonSegment(
            value: 2,
            label: Text(context.tr('ကုန်ပြီ', 'Sold out')),
          ),
        ],
        selected: {_filter},
        onSelectionChanged: withSelectionImpact(
          (values) => setState(() => _filter = values.first),
        ),
      ),
      icon: Icons.inventory_2_outlined,
      hint: context.tr('ပစ္စည်းရှာရန်...', 'Search products…'),
      count: '${context.tr('ပစ္စည်းအားလုံး', 'All items')} · ${items.length}',
      onAdd: () => showInventoryAddSheet(
        context,
        onCreateNew: () => showEntrySheet(context, EntryType.product),
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => ProductRow(items[index]),
    );
  }
}

class CustomersPage extends ConsumerStatefulWidget {
  const CustomersPage({super.key});
  @override
  ConsumerState<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<CustomersPage> {
  int _filter = 0;
  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchProvider).toLowerCase();
    final items = ref
        .watch(customersProvider)
        .where((p) => p.name.toLowerCase().contains(query))
        .where(
          (p) => switch (_filter) {
            1 => p.debt > 0,
            2 => p.debt <= 0,
            _ => true,
          },
        )
        .toList();
    return ListPage(
      title: context.tr('ဖောက်သည်များ', 'Customers'),
      filters: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: 0, label: Text(context.tr('အားလုံး', 'All'))),
          ButtonSegment(
            value: 1,
            label: Text(context.tr('အကြွေးရှိ', 'With debt')),
          ),
          ButtonSegment(
            value: 2,
            label: Text(context.tr('အကြွေးမရှိ', 'No debt')),
          ),
        ],
        selected: {_filter},
        onSelectionChanged: withSelectionImpact(
          (values) => setState(() => _filter = values.first),
        ),
      ),
      icon: Icons.people_outline,
      hint: context.tr('ဖောက်သည်ရှာရန်...', 'Search customers…'),
      count: '${context.tr('ဖောက်သည်', 'Customers')} · ${items.length}',
      onAdd: () => showEntrySheet(context, EntryType.customer),
      itemCount: items.length,
      itemBuilder: (context, index) => CustomerRow(items[index]),
    );
  }
}

class ListPage extends ConsumerWidget {
  const ListPage({
    super.key,
    required this.title,
    required this.icon,
    required this.filters,
    required this.hint,
    required this.count,
    required this.onAdd,
    required this.itemCount,
    required this.itemBuilder,
  });
  final String title, hint, count;
  final IconData icon;
  final Widget filters;
  final VoidCallback onAdd;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    bottom: false,
    child: CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LedgerHeader(
                  title: title,
                  icon: icon,
                  action: IconButton(
                    tooltip: context.tr('ထည့်မည်', 'Add'),
                    onPressed: withLightImpact(onAdd),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => ref.read(searchProvider.notifier).state = v,
                  decoration: InputDecoration(
                    hintText: hint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(width: double.infinity, child: filters),
                const SizedBox(height: 8),
                SectionTitle(
                  count,
                  action: context.tr('＋ ထည့်မည်', '＋ Add'),
                  onTap: withLightImpact(onAdd),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
          sliver: SliverList.builder(
            itemCount: itemCount,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: RepaintBoundary(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: shopPanel(context, radius: 16),
                  child: itemBuilder(context, index),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
