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
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: divider
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: appLineColor(context))),
            )
          : null,
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFECE9FF),
            child: Text(
              customer.name.substring(0, 1),
              style: const TextStyle(
                color: Color(0xFF6659B1),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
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
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Text(
            '${customer.debt} Ks',
            style: const TextStyle(
              color: red,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchProvider).toLowerCase();
    final items = ref
        .watch(productsProvider)
        .where((p) => p.name.toLowerCase().contains(query))
        .toList();
    return ListPage(
      title: 'ပစ္စည်းလက်ကျန်',
      hint: 'ပစ္စည်းရှာရန်...',
      count: 'ပစ္စည်းအားလုံး · ${items.length}',
      onAdd: () => showInventoryAddSheet(
        context,
        onCreateNew: () => showEntrySheet(context, EntryType.product),
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => ProductRow(items[index]),
    );
  }
}

class CustomersPage extends ConsumerWidget {
  const CustomersPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchProvider).toLowerCase();
    final items = ref
        .watch(customersProvider)
        .where((p) => p.name.toLowerCase().contains(query))
        .toList();
    return ListPage(
      title: 'ဖောက်သည်များ',
      hint: 'ဖောက်သည်ရှာရန်...',
      count: 'ဖောက်သည် · ${items.length}',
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
    required this.hint,
    required this.count,
    required this.onAdd,
    required this.itemCount,
    required this.itemBuilder,
  });
  final String title, hint, count;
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
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => ref.read(searchProvider.notifier).state = v,
                  decoration: InputDecoration(
                    hintText: hint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: appRaisedSurface(context),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: accent, width: 1.2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 18),
                SectionTitle(
                  count,
                  action: '＋ ထည့်မည်',
                  onTap: withLightImpact(onAdd),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 110),
          sliver: SliverList.builder(
            itemCount: itemCount,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: RepaintBoundary(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: appRaisedSurface(context),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .035),
                        blurRadius: 0,
                        offset: const Offset(4, 5),
                      ),
                    ],
                  ),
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
