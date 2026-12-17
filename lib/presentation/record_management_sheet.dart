import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/core/ledger_language.dart';

import 'press_feedback.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/shop_models.dart';
import 'shop_controller.dart';
import 'form_chrome.dart';

Future<void> showProductManagement(BuildContext context, Product product) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ProductManagementSheet(product: product),
    );
Future<void> showCustomerManagement(BuildContext context, Customer customer) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CustomerManagementSheet(customer: customer),
    );

class ProductManagementSheet extends ConsumerStatefulWidget {
  const ProductManagementSheet({super.key, required this.product});
  final Product product;
  @override
  ConsumerState<ProductManagementSheet> createState() =>
      _ProductManagementSheetState();
}

class _ProductManagementSheetState
    extends ConsumerState<ProductManagementSheet> {
  late final name = TextEditingController(text: widget.product.name);
  late final sku = TextEditingController(text: widget.product.sku);
  late final cost = TextEditingController(text: '${widget.product.costPrice}');
  late final price = TextEditingController(text: '${widget.product.salePrice}');
  late final low = TextEditingController(
    text: '${widget.product.lowStockLimit}',
  );
  @override
  void dispose() {
    name.dispose();
    sku.dispose();
    cost.dispose();
    price.dispose();
    low.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ManagementForm(
    title: context.tr('ပစ္စည်းပြင်ဆင်ရန်', 'Edit product'),
    fields: [
      ManagementField(
        controller: name,
        label: context.tr('ပစ္စည်းအမည်', 'Product name'),
      ),
      ManagementField(controller: sku, label: context.tr('ပစ္စည်းကုဒ်', 'SKU')),
      ManagementField(
        controller: cost,
        label: context.tr('ဝယ်စျေး', 'Cost price'),
        numeric: true,
      ),
      ManagementField(
        controller: price,
        label: context.tr('ရောင်းစျေး', 'Selling price'),
        numeric: true,
      ),
      ManagementField(
        controller: low,
        label: context.tr('လက်ကျန်သတိပေးပမာဏ', 'Low stock level'),
        numeric: true,
      ),
    ],
    onSave: () async {
      await ref
          .read(shopProvider.notifier)
          .updateProduct(
            widget.product.copyWith(
              name: name.text.trim(),
              sku: sku.text.trim(),
              costPrice: int.tryParse(cost.text) ?? 0,
              salePrice: int.tryParse(price.text) ?? 0,
              lowStockLimit: int.tryParse(low.text) ?? 5,
            ),
          );
      if (context.mounted) Navigator.pop(context);
    },
    onDelete: () async {
      await ref.read(shopProvider.notifier).deleteProduct(widget.product);
      if (context.mounted) Navigator.pop(context);
    },
  );
}

class CustomerManagementSheet extends ConsumerStatefulWidget {
  const CustomerManagementSheet({super.key, required this.customer});
  final Customer customer;
  @override
  ConsumerState<CustomerManagementSheet> createState() =>
      _CustomerManagementSheetState();
}

class _CustomerManagementSheetState
    extends ConsumerState<CustomerManagementSheet> {
  late final name = TextEditingController(text: widget.customer.name);
  late final phone = TextEditingController(text: widget.customer.phone);
  late final address = TextEditingController(text: widget.customer.address);
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ManagementForm(
    title: context.tr('ဖောက်သည်ပြင်ဆင်ရန်', 'Edit customer'),
    fields: [
      ManagementField(controller: name, label: context.tr('အမည်', 'Name')),
      ManagementField(controller: phone, label: context.tr('ဖုန်း', 'Phone')),
      ManagementField(
        controller: address,
        label: context.tr('လိပ်စာ', 'Address'),
      ),
    ],
    onSave: () async {
      await ref
          .read(shopProvider.notifier)
          .updateCustomer(
            widget.customer.copyWith(
              name: name.text.trim(),
              phone: phone.text.trim(),
              address: address.text.trim(),
            ),
          );
      if (context.mounted) Navigator.pop(context);
    },
    onDelete: () async {
      await ref.read(shopProvider.notifier).deleteCustomer(widget.customer);
      if (context.mounted) Navigator.pop(context);
    },
  );
}

class ManagementForm extends StatelessWidget {
  const ManagementForm({
    super.key,
    required this.title,
    required this.fields,
    required this.onSave,
    required this.onDelete,
  });
  final String title;
  final List<Widget> fields;
  final Future<void> Function() onSave, onDelete;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        22,
        18,
        MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeading(title: title, icon: Icons.edit_outlined),
            const SizedBox(height: 10),
            ...fields,
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: withLightImpact(() => _run(context, onSave)),
                child: Text(context.tr('ပြင်ဆင်သိမ်းမည်', 'Save changes')),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: withLightImpact(() => _confirmDelete(context)),
                child: Text(
                  context.tr('ဖျက်မည်', 'Delete'),
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.tr('ဖျက်ရန်သေချာပါသလား', 'Confirm deletion?')),
        content: Text(
          context.tr(
            'မှတ်တမ်းဟောင်းများအတွက် အချက်အလက်ကို လုံခြုံစွာ သိမ်းထားပါမည်။',
            'Previous records will be retained.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: withLightImpact(() => Navigator.pop(context, false)),
            child: Text(context.tr('မဖျက်ပါ', 'Cancel')),
          ),
          FilledButton(
            onPressed: withLightImpact(() => Navigator.pop(context, true)),
            child: Text(context.tr('ဖျက်မည်', 'Delete')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) await _run(context, onDelete);
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppErrorMessage.from(error, english: context.english)),
        ),
      );
    }
  }
}

class ManagementField extends StatelessWidget {
  const ManagementField({
    super.key,
    required this.controller,
    required this.label,
    this.numeric = false,
  });
  final TextEditingController controller;
  final String label;
  final bool numeric;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextField(
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
    ),
  );
}
