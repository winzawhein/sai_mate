import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/core/ledger_language.dart';

import 'press_feedback.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/shop_models.dart';
import 'shop_controller.dart';

const _green = Color(0xffb51d19);

final inventoryChooserSearchProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);

class InventoryAddChoice {
  const InventoryAddChoice.newProduct() : product = null;
  const InventoryAddChoice.existing(this.product);
  final Product? product;
  bool get createsNewProduct => product == null;
}

Future<void> showInventoryAddSheet(
  BuildContext context, {
  required VoidCallback onCreateNew,
}) async {
  final choice = await showModalBottomSheet<InventoryAddChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => InventoryAddSheet(onCreateNew: onCreateNew),
  );
  if (choice == null || !context.mounted) return;
  if (choice.createsNewProduct) {
    onCreateNew();
  } else {
    await showExistingStockSheet(context, choice.product!);
  }
}

class InventoryAddSheet extends ConsumerWidget {
  const InventoryAddSheet({super.key, required this.onCreateNew});
  final VoidCallback onCreateNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref
        .watch(inventoryChooserSearchProvider)
        .trim()
        .toLowerCase();
    final products = ref
        .watch(productsProvider)
        .where(
          (product) =>
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.sku.toLowerCase().contains(query),
        )
        .toList();
    return SafeArea(
      child: Container(
        height: MediaQuery.sizeOf(context).height * .86,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('ပစ္စည်း ထည့်ရန်', 'Add stock'),
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          context.tr(
                            'ရှိပြီးသားပစ္စည်း သို့မဟုတ် အသစ်ရွေးပါ',
                            'Select an existing or new product',
                          ),
                          style: TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: withLightImpact(() => Navigator.pop(context)),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Material(
                color: Colors.transparent,
                elevation: 5,
                shadowColor: const Color(0x401C6D5B),
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Ink(
                  decoration: const BoxDecoration(color: Color(0xffb51d19)),
                  child: InkWell(
                    onTap: withLightImpact(() {
                      Navigator.pop(
                        context,
                        const InventoryAddChoice.newProduct(),
                      );
                    }),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 23,
                            backgroundColor: Color(0x33FFFFFF),
                            child: Icon(
                              Icons.add_box_rounded,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
                          SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr(
                                    'ပစ္စည်းအသစ် ဖန်တီးမည်',
                                    'Create new product',
                                  ),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  context.tr(
                                    'စာရင်းထဲတွင် မရှိသေးသောပစ္စည်း',
                                    'Not in inventory',
                                  ),
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: TextField(
                onChanged: (value) =>
                    ref.read(inventoryChooserSearchProvider.notifier).state =
                        value,
                decoration: InputDecoration(
                  hintText: context.tr(
                    'ရှိပြီးသား ပစ္စည်းအမည် သို့မဟုတ် ပစ္စည်းကုဒ် ရှာရန်',
                    'Search by name or SKU',
                  ),
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 6, 18, 6),
              child: Text(
                context.tr(
                  'ရှိပြီးသားပစ္စည်းကို လက်ကျန်ထည့်ရန်',
                  'Add to an existing product',
                ),
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: products.isEmpty
                  ? Center(
                      child: Text(
                        context.tr('ပစ္စည်းမတွေ့ပါ', 'No products found'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
                      itemCount: products.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) =>
                          ExistingProductTile(product: products[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExistingProductTile extends StatelessWidget {
  const ExistingProductTile({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    borderRadius: BorderRadius.circular(16),
    child: ListTile(
      onTap: withLightImpact(() {
        Navigator.pop(context, InventoryAddChoice.existing(product));
      }),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: Color(0xFFFFE7D6),
          borderRadius: BorderRadius.all(Radius.circular(13)),
        ),
        child: const Icon(Icons.inventory_2_rounded, color: Color(0xffb51d19)),
      ),
      title: Text(
        product.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${product.sku} · ${product.stock} ${context.tr('ခု ကျန်', 'left')}',
      ),
      trailing: Icon(
        Icons.add_circle_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

Future<void> showExistingStockSheet(BuildContext context, Product product) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ExistingStockSheet(product: product),
    );

class ExistingStockSheet extends ConsumerStatefulWidget {
  const ExistingStockSheet({super.key, required this.product});
  final Product product;
  @override
  ConsumerState<ExistingStockSheet> createState() => _ExistingStockSheetState();
}

class _ExistingStockSheetState extends ConsumerState<ExistingStockSheet> {
  final quantity = TextEditingController();
  late final cost = TextEditingController(text: '${widget.product.costPrice}');
  @override
  void dispose() {
    quantity.dispose();
    cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      18,
      22,
      18,
      MediaQuery.viewInsetsOf(context).bottom + 22,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.product.name,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        Text(
          '${context.tr('လက်ရှိ', 'Current stock')} ${widget.product.stock} ${context.tr('ခု ကျန်', 'left')}',
        ),
        const SizedBox(height: 14),
        TextField(
          controller: quantity,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.tr('ထည့်မည့်အရေအတွက်', 'Quantity to add'),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: cost,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.tr('တစ်ခုဝယ်စျေး', 'Unit cost'),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(15)),
            onPressed: withLightImpact(_save),
            child: Text(context.tr('လက်ကျန်ထည့်မည်', 'Add stock')),
          ),
        ),
      ],
    ),
  );

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final count = int.tryParse(quantity.text) ?? 0;
    if (count <= 0) return;
    final product = widget.product.copyWith(
      costPrice: int.tryParse(cost.text) ?? widget.product.costPrice,
    );
    try {
      await ref
          .read(shopProvider.notifier)
          .checkoutPurchase(
            items: [CartLine(product: product, quantity: count)],
          );
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppErrorMessage.from(error, english: context.english)),
        ),
      );
      return;
    }
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${widget.product.name} +$count ${context.tr('ခု ထည့်ပြီးပါပြီ', 'added')} · ${NumberFormat('#,##0').format(product.costPrice * count)} ${context.currency}',
        ),
        backgroundColor: _green,
      ),
    );
  }
}
