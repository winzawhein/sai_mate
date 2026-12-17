import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/core/ledger_language.dart';
import 'package:sai_mate/presentation/widgets/ledger_art.dart';

import 'catalog/product_widgets.dart';
import '../core/app_style.dart';
import 'press_feedback.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/shop_models.dart';
import 'shop_controller.dart';
import 'form_chrome.dart';

const _green = Color(0xffb51d19);

class SaleCartController extends StateNotifier<List<CartLine>> {
  SaleCartController() : super(const []);
  void add(Product product) {
    final index = state.indexWhere((line) => line.product.id == product.id);
    if (index < 0) {
      state = [...state, CartLine(product: product, quantity: 1)];
    } else {
      change(product.id, state[index].quantity + 1);
    }
  }

  void change(String productId, int quantity) {
    if (quantity <= 0) {
      state = state.where((line) => line.product.id != productId).toList();
      return;
    }
    state = [
      for (final line in state)
        if (line.product.id == productId)
          line.copyWith(quantity: quantity.clamp(1, line.product.stock))
        else
          line,
    ];
  }
}

final saleCartProvider =
    StateNotifierProvider.autoDispose<SaleCartController, List<CartLine>>(
      (ref) => SaleCartController(),
    );
final saleCreditProvider = StateProvider.autoDispose<bool>((ref) => false);
final saleCustomerProvider = StateProvider.autoDispose<String?>((ref) => null);
final saleDiscountProvider = StateProvider.autoDispose<int>((ref) => 0);
final saleReceivedProvider = StateProvider.autoDispose<int>((ref) => 0);
final salePaymentMethodProvider = StateProvider.autoDispose<String>(
  (ref) => 'cash',
);

class SaleCartSheet extends ConsumerWidget {
  const SaleCartSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider).valueOrNull;
    final cart = ref.watch(saleCartProvider);
    final credit = ref.watch(saleCreditProvider);
    final discount = ref.watch(saleDiscountProvider);
    final received = ref.watch(saleReceivedProvider);
    final paymentMethod = ref.watch(salePaymentMethodProvider);
    final subtotal = cart.fold<int>(0, (sum, line) => sum + line.total);
    final total = (subtotal - discount).clamp(0, subtotal);
    final change = credit || paymentMethod != 'cash'
        ? 0
        : (received - total).clamp(0, received);
    final availableProducts = <String, Product>{
      for (final product in shop?.products ?? const <Product>[])
        if (product.stock > 0) product.id: product,
    };
    final cartRevision = cart
        .map((line) => '${line.product.id}:${line.quantity}')
        .join('|');
    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .9,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: Theme.of(context).inputDecorationTheme
                  .copyWith(
                    isDense: false,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
              visualDensity: VisualDensity.standard,
            ),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 12, 0),
                    child: FormHeading(
                      title: context.tr('အရောင်းစာရင်း', 'Sale cart'),
                      icon: Icons.shopping_bag_rounded,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(cartRevision),
                      initialValue: null,
                      isExpanded: true,
                      menuMaxHeight: 360,
                      decoration: InputDecoration(
                        labelText: context.tr('ပစ္စည်းထည့်ရန်', 'Add item'),
                      ),
                      items: availableProducts.values
                          .map(
                            (product) => DropdownMenuItem(
                              value: product.id,
                              child: Text(
                                '${product.name} · ${product.stock} ${context.tr('ကျန်', 'left')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (productId) {
                        final product = availableProducts[productId];
                        if (product != null) {
                          ref.read(saleCartProvider.notifier).add(product);
                        }
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: cart.isEmpty
                        ? CartEmptyState(
                            message: context.tr(
                              'ရောင်းမည့်ပစ္စည်း ထည့်ပါ',
                              'Add items to sell',
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(18),
                            itemCount: cart.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) =>
                                CartLineTile(line: cart[index]),
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                    decoration: shopPanel(context, radius: 12),
                    child: Column(
                      children: [
                        if (credit)
                          DropdownButtonFormField<String>(
                            initialValue: ref.watch(saleCustomerProvider),
                            decoration: InputDecoration(
                              labelText: context.tr(
                                'အကြွေးယူသည့် ဖောက်သည်',
                                'Customer',
                              ),
                            ),
                            items: (shop?.customers ?? const <Customer>[])
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                ref.read(saleCustomerProvider.notifier).state =
                                    value,
                          ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.tr(
                                  'အကြွေးဖြင့် ရောင်းမည်',
                                  'Credit sale',
                                ),
                              ),
                            ),
                            Switch(
                              value: credit,
                              onChanged: withSelectionImpact<bool>(
                                (value) =>
                                    ref
                                            .read(saleCreditProvider.notifier)
                                            .state =
                                        value,
                              ),
                            ),
                          ],
                        ),
                        if (!credit) ...[
                          SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: 'cash',
                                icon: Icon(Icons.payments_rounded),
                                label: Text(context.tr('ငွေသား', 'Cash')),
                              ),
                              ButtonSegment(
                                value: 'mobile',
                                icon: Icon(Icons.phone_android_rounded),
                                label: Text(
                                  context.tr('မိုဘိုင်းငွေချေ', 'Mobile Pay'),
                                ),
                              ),
                            ],
                            selected: {paymentMethod},
                            onSelectionChanged: withSelectionImpact(
                              (values) =>
                                  ref
                                      .read(salePaymentMethodProvider.notifier)
                                      .state = values
                                      .first,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        TextField(
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: context.tr('လျှော့စျေး', 'Discount'),
                            prefixText: '${context.currency} ',
                          ),
                          onChanged: (value) =>
                              ref.read(saleDiscountProvider.notifier).state =
                                  int.tryParse(value) ?? 0,
                        ),
                        if (!credit && paymentMethod == 'cash') ...[
                          const SizedBox(height: 10),
                          TextField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: context.tr('လက်ခံရရှိငွေ', 'Received'),
                              prefixText: '${context.currency} ',
                            ),
                            onChanged: (value) =>
                                ref.read(saleReceivedProvider.notifier).state =
                                    int.tryParse(value) ?? 0,
                          ),
                        ],
                        const SizedBox(height: 12),
                        _ReceiptAmount(
                          label: context.tr(
                            'လျှော့စျေးမပါ စုစုပေါင်း',
                            'Subtotal',
                          ),
                          value:
                              '${NumberFormat('#,##0').format(subtotal)} ${context.currency}',
                        ),
                        const DoubleRule(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              context.tr('စုစုပေါင်း', 'Total'),
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${NumberFormat('#,##0').format(total)} ${context.currency}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        if (!credit && paymentMethod == 'cash') ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(context.tr('ပြန်အမ်းငွေ', 'Change')),
                              Text(
                                '${NumberFormat('#,##0').format(change)} ${context.currency}',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                            ),
                            onPressed: withLightImpact(
                              cart.isEmpty ||
                                      (!credit &&
                                          paymentMethod == 'cash' &&
                                          received < total)
                                  ? null
                                  : () => _checkout(
                                      context,
                                      ref,
                                      cart,
                                      credit,
                                      discount,
                                      total,
                                      received,
                                      paymentMethod,
                                    ),
                            ),
                            child: Text(
                              context.tr('အရောင်းအတည်ပြုမည်', 'Confirm sale'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _checkout(
    BuildContext context,
    WidgetRef ref,
    List<CartLine> cart,
    bool credit,
    int discount,
    int total,
    int received,
    String paymentMethod,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final customer = ref.read(saleCustomerProvider);
      if (credit && customer == null) {
        throw FormatException(
          context.tr('ဖောက်သည်ရွေးချယ်ပါ', 'Select a customer'),
        );
      }
      await ref
          .read(shopProvider.notifier)
          .checkoutSale(
            items: cart,
            customerId: customer,
            debt: credit,
            discount: discount,
            paymentMethod: credit ? 'credit' : paymentMethod,
          );
      if (!context.mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            context.tr('အရောင်းပြီးမြောက်ပါပြီ ✓', 'Sale recorded ✓'),
          ),
          backgroundColor: _green,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!navigator.mounted) return;
      await showModalBottomSheet<void>(
        context: navigator.context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => SaleReceiptSheet(
          lines: cart,
          discount: discount,
          total: total,
          received: credit || paymentMethod != 'cash' ? total : received,
          change: credit || paymentMethod != 'cash'
              ? 0
              : (received - total).clamp(0, received),
          paymentMethod: credit ? 'credit' : paymentMethod,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppErrorMessage.from(error, english: context.english)),
          backgroundColor: Colors.red.shade800,
        ),
      );
    }
  }
}

class SaleReceiptSheet extends StatelessWidget {
  const SaleReceiptSheet({
    super.key,
    required this.lines,
    required this.discount,
    required this.total,
    required this.received,
    required this.change,
    required this.paymentMethod,
  });

  final List<CartLine> lines;
  final int discount, total, received, change;
  final String paymentMethod;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat('#,##0');
    final methodLabel = switch (paymentMethod) {
      'credit' => context.tr('အကြွေး', 'Credit'),
      'mobile' => context.tr('မိုဘိုင်းငွေချေ', 'Mobile Pay'),
      _ => context.tr('ငွေသား', 'Cash'),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LedgerBrand(action: Icon(Icons.check_circle_outline)),
          const DoubleRule(),
          const SizedBox(height: 12),
          Text(
            context.tr('အရောင်းပြီးမြောက်ပါပြီ', 'Sale complete'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: lines.length,
              separatorBuilder: (_, _) => const Divider(height: 16),
              itemBuilder: (_, index) {
                final line = lines[index];
                return Row(
                  children: [
                    Expanded(child: Text(line.product.name)),
                    Text(
                      '${line.quantity} × ${format.format(line.product.salePrice)}',
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          const DoubleRule(),
          _ReceiptAmount(
            label: context.tr('ပေးချေမှု', 'Payment'),
            value: methodLabel,
          ),
          if (discount > 0)
            _ReceiptAmount(
              label: context.tr('လျှော့စျေး', 'Discount'),
              value: '${format.format(discount)} ${context.currency}',
            ),
          _ReceiptAmount(
            label: context.tr('စုစုပေါင်း', 'Total'),
            value: '${format.format(total)} ${context.currency}',
            strong: true,
          ),
          if (paymentMethod == 'cash') ...[
            _ReceiptAmount(
              label: context.tr('လက်ခံငွေ', 'Received'),
              value: '${format.format(received)} ${context.currency}',
            ),
            _ReceiptAmount(
              label: context.tr('ပြန်အမ်းငွေ', 'Change'),
              value: '${format.format(change)} ${context.currency}',
              strong: true,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: withLightImpact(() => Navigator.pop(context)),
            child: Text(context.tr('ပြီးပါပြီ', 'Done')),
          ),
        ],
      ),
    );
  }
}

class _ReceiptAmount extends StatelessWidget {
  const _ReceiptAmount({
    required this.label,
    required this.value,
    this.strong = false,
  });
  final String label, value;
  final bool strong;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            color: strong ? Theme.of(context).colorScheme.primary : null,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class CartLineTile extends ConsumerWidget {
  const CartLineTile({super.key, required this.line});
  final CartLine line;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: line.product.imageUrl != null
                  ? Image.network(
                      line.product.imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: 96,
                      errorBuilder: (_, _, _) => const ProductImageFallback(),
                    )
                  : const ProductImageFallback(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.product.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${NumberFormat('#,##0').format(line.product.salePrice)} ${context.currency} / ${context.tr('ခု', 'unit')}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: withLightImpact(
              () => ref
                  .read(saleCartProvider.notifier)
                  .change(line.product.id, line.quantity - 1),
            ),
            icon: const Icon(Icons.remove_rounded),
          ),
          Text(
            '${line.quantity}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          IconButton(
            onPressed: withLightImpact(
              line.quantity >= line.product.stock
                  ? null
                  : () => ref
                        .read(saleCartProvider.notifier)
                        .change(line.product.id, line.quantity + 1),
            ),
            icon: const Icon(Icons.add_rounded),
          ),
          Text(
            '${NumberFormat('#,##0').format(line.total)} ${context.currency}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}
