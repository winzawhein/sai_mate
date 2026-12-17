import 'package:sai_mate/core/ledger_language.dart';

import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sai_mate/core/app_style.dart';
import 'package:sai_mate/core/entry_type.dart';
import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/presentation/catalog/product_widgets.dart';
import 'package:sai_mate/domain/shop_models.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/sale_cart_sheet.dart';
import 'package:sai_mate/presentation/purchase_cart_sheet.dart';
import 'package:sai_mate/presentation/form_chrome.dart';
import 'package:sai_mate/presentation/press_feedback.dart';

void showEntrySheet(BuildContext context, EntryType type) {
  if (type == EntryType.sale) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SaleCartSheet(),
    );
    return;
  }
  if (type == EntryType.purchase) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PurchaseCartSheet(),
    );
    return;
  }
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => EntryFormSheet(type: type),
  );
}

class EntryFormSheet extends ConsumerStatefulWidget {
  const EntryFormSheet({super.key, required this.type});
  final EntryType type;
  @override
  ConsumerState<EntryFormSheet> createState() => _EntryFormSheetState();
}

class _EntryFormSheetState extends ConsumerState<EntryFormSheet> {
  final first = TextEditingController(),
      second = TextEditingController(),
      third = TextEditingController(),
      fourth = TextEditingController(),
      fifth = TextEditingController();
  DateTime? debtDueDate;
  final productImageProvider =
      StateProvider.autoDispose<ProductImageSelection?>((ref) => null);
  @override
  void dispose() {
    first.dispose();
    second.dispose();
    third.dispose();
    fourth.dispose();
    fifth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(shopProvider).valueOrNull;
    final productImage = ref.watch(productImageProvider);
    final title = {
      EntryType.sale: context.tr('ရောင်းချမှု မှတ်တမ်း', 'Sale'),
      EntryType.purchase: context.tr('ဝယ်ယူမှု မှတ်တမ်း', 'Purchase'),
      EntryType.customer: context.tr('ဖောက်သည်အသစ်', 'New customer'),
      EntryType.debt: context.tr('အကြွေး မှတ်တမ်း', 'Debt entry'),
      EntryType.product: context.tr('ပစ္စည်းအသစ်', 'New product'),
    }[widget.type]!;
    final productFlow =
        widget.type == EntryType.sale || widget.type == EntryType.purchase;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        decoration: BoxDecoration(
          color: appSurface(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormHeading(
                title: title,
                icon: widget.type == EntryType.debt
                    ? Icons.receipt_long_rounded
                    : widget.type == EntryType.customer
                    ? Icons.person_add_alt_1_rounded
                    : Icons.inventory_2_outlined,
              ),
              if (productFlow)
                SelectField(
                  label: context.tr('ပစ္စည်း', 'Product'),
                  items: shop?.products ?? const [],
                  onChanged: (v) =>
                      ref.read(selectedProductProvider.notifier).state = v,
                ),
              if (widget.type == EntryType.debt)
                CustomerSelect(
                  items: shop?.customers ?? const [],
                  onChanged: (v) =>
                      ref.read(selectedCustomerProvider.notifier).state = v,
                ),
              if (widget.type == EntryType.customer) ...[
                FormFieldBox(
                  controller: first,
                  label: context.tr('အမည်', 'Name'),
                ),
                FormFieldBox(
                  controller: second,
                  label: context.tr('ဖုန်းနံပါတ်', 'Phone'),
                ),
              ],
              if (widget.type == EntryType.product) ...[
                ProductImagePickerField(
                  selection: productImage,
                  onTap: _pickProductImage,
                ),
                FormFieldBox(
                  controller: first,
                  label: context.tr('ပစ္စည်းအမည်', 'Product name'),
                ),
                FormFieldBox(
                  controller: second,
                  label: context.tr('ပစ္စည်းကုဒ်', 'SKU'),
                ),
                FormFieldBox(
                  controller: third,
                  label: context.tr('ဝယ်စျေး', 'Cost price'),
                  numeric: true,
                ),
                FormFieldBox(
                  controller: fourth,
                  label: context.tr('ရောင်းစျေး', 'Selling price'),
                  numeric: true,
                ),
                FormFieldBox(
                  controller: fifth,
                  label: context.tr('စတင်လက်ကျန် အရေအတွက်', 'Initial stock'),
                  numeric: true,
                ),
              ],
              if (productFlow || widget.type == EntryType.debt)
                FormFieldBox(
                  controller: first,
                  label: widget.type == EntryType.debt
                      ? context.tr('အကြွေးပမာဏ', 'Debt amount')
                      : context.tr('အရေအတွက်', 'Quantity'),
                  numeric: true,
                ),
              if (widget.type == EntryType.debt) ...[
                FormFieldBox(
                  controller: second,
                  label: context.tr('မှတ်ချက်', 'Note'),
                ),
                const SizedBox(height: 10),
                Material(
                  color: appRaisedSurface(context),
                  borderRadius: BorderRadius.circular(16),
                  child: ListTile(
                    leading: Icon(
                      Icons.event_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(context.tr('ပေးချေရမည့်ရက်', 'Due date')),
                    subtitle: Text(
                      debtDueDate == null
                          ? context.tr('သတ်မှတ်ရန် နှိပ်ပါ', 'Tap to set')
                          : context.ledgerDate(debtDueDate!),
                    ),
                    trailing: debtDueDate == null
                        ? const Icon(Icons.chevron_right_rounded)
                        : IconButton(
                            tooltip: context.tr('ရက်ဖယ်ရှားရန်', 'Clear date'),
                            onPressed: withLightImpact(
                              () => setState(() => debtDueDate = null),
                            ),
                            icon: const Icon(Icons.close_rounded),
                          ),
                    onTap: withLightImpact(_pickDebtDueDate),
                  ),
                ),
              ],
              const SizedBox(height: 17),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(13),
                  ),
                  onPressed: withLightImpact(_save),
                  child: Text(context.tr('သိမ်းမည်', 'Save')),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: withLightImpact(() => Navigator.pop(context)),
                  child: Text(context.tr('ပယ်ဖျက်မည်', 'Cancel')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final english = context.english;
    final messenger = ScaffoldMessenger.of(context);
    var succeeded = false;
    var resultMessage = context.tr('သိမ်းဆည်းပြီးပါပြီ ✓', 'Saved ✓');
    try {
      final c = ref.read(shopProvider.notifier),
          qty = int.tryParse(first.text) ?? 0;
      final selectedProduct = ref.read(selectedProductProvider);
      final selectedCustomer = ref.read(selectedCustomerProvider);
      if ((widget.type == EntryType.sale ||
              widget.type == EntryType.purchase) &&
          (selectedProduct == null || selectedProduct.isEmpty)) {
        throw FormatException(
          context.tr('ပစ္စည်းတစ်ခု ရွေးချယ်ပါ', 'Select a product'),
        );
      }
      if (widget.type == EntryType.debt &&
          (selectedCustomer == null || selectedCustomer.isEmpty)) {
        throw FormatException(
          context.tr('ဖောက်သည်တစ်ဦး ရွေးချယ်ပါ', 'Select a customer'),
        );
      }
      if ((widget.type == EntryType.sale ||
              widget.type == EntryType.purchase ||
              widget.type == EntryType.debt) &&
          qty <= 0) {
        throw FormatException(
          context.tr('အရေအတွက်သည် 0 ထက် ကြီးရမည်', 'Quantity must be positive'),
        );
      }
      switch (widget.type) {
        case EntryType.customer:
          await c.addCustomer(first.text, second.text);
        case EntryType.product:
          await c.addProduct(
            name: first.text,
            sku: second.text,
            cost: int.tryParse(third.text) ?? 0,
            price: int.tryParse(fourth.text) ?? 0,
            stock: int.tryParse(fifth.text) ?? 0,
            imageBytes: ref.read(productImageProvider)?.bytes,
            imageExtension: ref.read(productImageProvider)?.extension,
          );
        case EntryType.sale:
          await c.sell(productId: selectedProduct!, quantity: qty);
        case EntryType.purchase:
          await c.purchase(productId: selectedProduct!, quantity: qty);
        case EntryType.debt:
          await c.addDebt(
            customerId: selectedCustomer!,
            amount: qty,
            dueDate: debtDueDate,
            note: second.text.trim(),
          );
      }
      succeeded = true;
    } catch (error) {
      developer.log('Form save failed', name: 'SaiMate.UI', error: error);
      resultMessage = AppErrorMessage.from(error, english: english);
    }
    if (!mounted) return;
    ref.read(selectedProductProvider.notifier).state = null;
    ref.read(selectedCustomerProvider.notifier).state = null;
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(resultMessage),
          backgroundColor: succeeded ? green : const Color(0xFF9F3A36),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: succeeded ? 2 : 4),
        ),
      );
  }

  Future<void> _pickProductImage() async {
    final english = context.english;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final selection = await ProductImagePicker.pick(context);
      if (selection == null || !mounted) return;
      ref.read(productImageProvider.notifier).state = selection;
    } catch (error, stack) {
      developer.log(
        'Image picker failed',
        name: 'SaiMate.UI',
        error: error,
        stackTrace: stack,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppErrorMessage.from(error, english: english)),
          backgroundColor: const Color(0xFF9F3A36),
        ),
      );
    }
  }

  Future<void> _pickDebtDueDate() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: debtDueDate ?? today.add(const Duration(days: 7)),
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );
    if (selected != null && mounted) setState(() => debtDueDate = selected);
  }
}

class FormFieldBox extends StatelessWidget {
  const FormFieldBox({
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
    padding: const EdgeInsets.only(top: 12),
    child: TextField(
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
    ),
  );
}

class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
  });
  final String label;
  final List<Product> items;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label),
      items: items
          .map((x) => DropdownMenuItem(value: x.id, child: Text(x.name)))
          .toList(),
      onChanged: onChanged,
    ),
  );
}

class CustomerSelect extends StatelessWidget {
  const CustomerSelect({
    super.key,
    required this.items,
    required this.onChanged,
  });
  final List<Customer> items;
  final ValueChanged<String?> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: context.tr('ဖောက်သည်', 'Customer'),
      ),
      items: items
          .map((x) => DropdownMenuItem(value: x.id, child: Text(x.name)))
          .toList(),
      onChanged: onChanged,
    ),
  );
}
