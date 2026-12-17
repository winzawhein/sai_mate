import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/core/ledger_language.dart';

import 'widgets/shop_widgets.dart';
import '../core/app_style.dart';
import 'press_feedback.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../domain/shop_models.dart';
import '../domain/shop_repository.dart';
import 'shop_controller.dart';
import 'form_chrome.dart';

const _green = Color(0xffb51d19), _orange = Color(0xffd39b3c);

enum ReportPeriod { week, month, year }

enum TransactionFilter { all, sales, purchases }

final reportPeriodProvider = StateProvider<ReportPeriod>(
  (ref) => ReportPeriod.month,
);
final transactionFilterProvider = StateProvider.autoDispose<TransactionFilter>(
  (ref) => TransactionFilter.all,
);
final transactionQueryProvider = StateProvider.autoDispose<String>((ref) => '');
final transactionHistoryProvider = FutureProvider<List<TransactionRecord>>((
  ref,
) async {
  // A completed sale or purchase refreshes shopProvider. Watching it here
  // invalidates the cached history immediately, even while this tab remains
  // mounted inside the app's IndexedStack.
  ref.watch(shopProvider);
  final repo = ref.watch(repositoryProvider);
  if (repo is! HistoryRepository) return const [];
  return (repo as HistoryRepository).loadTransactions();
});
final expensesProvider = FutureProvider<List<Expense>>((ref) async {
  ref.watch(shopProvider);
  final repository = ref.watch(repositoryProvider);
  if (repository is! ExpenseRepository) return const [];
  return (repository as ExpenseRepository).loadExpenses();
});

class AdvancedReportsPage extends ConsumerWidget {
  const AdvancedReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(transactionHistoryProvider);
    final expenses = ref.watch(expensesProvider).valueOrNull ?? const [];
    final period = ref.watch(reportPeriodProvider);
    return SafeArea(
      child: DefaultTabController(
        length: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: LedgerHeader(
                title: context.tr('အစီရင်ခံစာ', 'Reports'),
                icon: Icons.bar_chart_rounded,
              ),
            ),
            TabBar(
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2.5,
                ),
              ),
              labelColor: Theme.of(context).colorScheme.primary,
              indicatorColor: Theme.of(context).colorScheme.primary,
              dividerColor: Colors.transparent,
              tabs: [
                Tab(text: context.tr('သုံးသပ်ချက်', 'Overview')),
                Tab(text: context.tr('မှတ်တမ်း', 'History')),
              ],
            ),
            Expanded(
              child: history.when(
                data: (records) => TabBarView(
                  children: [
                    ReportOverview(
                      records: records,
                      expenses: expenses,
                      period: period,
                    ),
                    TransactionHistory(records: records),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(
                    AppErrorMessage.from(e, english: context.english),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportOverview extends ConsumerWidget {
  const ReportOverview({
    super.key,
    required this.records,
    required this.expenses,
    required this.period,
  });
  final List<TransactionRecord> records;
  final List<Expense> expenses;
  final ReportPeriod period;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final start = period == ReportPeriod.week
        ? now.subtract(const Duration(days: 7))
        : period == ReportPeriod.month
        ? DateTime(now.year, now.month)
        : DateTime(now.year);
    final filtered = records.where((r) => r.createdAt.isAfter(start)).toList();
    final sales = filtered
        .where((r) => r.sale)
        .fold<int>(0, (s, r) => s + r.total);
    final purchases = filtered
        .where((r) => !r.sale)
        .fold<int>(0, (s, r) => s + r.total);
    final profit = filtered
        .where((record) => record.sale)
        .fold<int>(0, (sum, record) => sum + record.grossProfit);
    final periodExpenses = expenses
        .where((expense) => expense.createdAt.isAfter(start))
        .fold<int>(0, (sum, expense) => sum + expense.amount);
    final netProfit = profit - periodExpenses;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        SegmentedButton<ReportPeriod>(
          showSelectedIcon: false,
          style: ButtonStyle(
            side: const WidgetStatePropertyAll(BorderSide.none),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(vertical: 14),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? _green
                  : Theme.of(context).colorScheme.surfaceContainerHigh,
            ),
            foregroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          segments: [
            ButtonSegment(
              value: ReportPeriod.week,
              label: Text(context.tr('၇ ရက်', '7 days')),
            ),
            ButtonSegment(
              value: ReportPeriod.month,
              label: Text(context.tr('ဒီလ', 'Month')),
            ),
            ButtonSegment(
              value: ReportPeriod.year,
              label: Text(context.tr('ဒီနှစ်', 'Year')),
            ),
          ],
          selected: {period},
          onSelectionChanged: withSelectionImpact(
            (v) => ref.read(reportPeriodProvider.notifier).state = v.first,
          ),
        ),
        const SizedBox(height: 16),
        MetricCard(
          title: context.tr('ရောင်းအား', 'Sales'),
          value: sales,
          color: _green,
          featured: true,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                title: context.tr('အဝယ်', 'Purchases'),
                value: purchases,
                color: _orange,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                title: context.tr('အကြမ်းအမြတ်', 'Gross profit'),
                value: profit,
                color: profit >= 0 ? _green : Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                title: context.tr('အသုံးစရိတ်', 'Expenses'),
                value: periodExpenses,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                title: context.tr('အသားတင်အမြတ်', 'Net profit'),
                value: netProfit,
                color: netProfit >= 0 ? _green : Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: withLightImpact(() => _showExpenseSheet(context, ref)),
            icon: const Icon(Icons.receipt_long_rounded),
            label: Text(context.tr('အသုံးစရိတ် ထည့်မည်', 'Add expense')),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          context.tr(
            'လုပ်ဆောင်မှု ${filtered.length} ခု',
            'Transactions: ${filtered.length}',
          ),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Future<void> _showExpenseSheet(BuildContext context, WidgetRef ref) async {
    final expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const ExpenseEntrySheet(),
    );
    if (expense == null || !context.mounted) return;
    try {
      final repository = ref.read(repositoryProvider);
      if (repository is! ExpenseRepository) return;
      await (repository as ExpenseRepository).createExpense(expense);
      ref.invalidate(expensesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('အသုံးစရိတ် သိမ်းပြီးပါပြီ ✓', 'Expense saved ✓'),
            ),
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrorMessage.from(error, english: context.english),
            ),
          ),
        );
      }
    }
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    this.featured = false,
  });
  final String title;
  final int value;
  final Color color;
  final bool featured;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: featured ? summaryPanel : shopPanel(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: featured
                ? gold
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${NumberFormat('#,##0').format(value)} ${context.currency}',
          style: TextStyle(
            color: featured
                ? Colors.white
                : Theme.of(context).colorScheme.primary,
            fontSize: featured ? 27 : 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class TransactionHistory extends ConsumerWidget {
  const TransactionHistory({super.key, required this.records});
  final List<TransactionRecord> records;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionFilterProvider);
    final query = ref.watch(transactionQueryProvider).trim().toLowerCase();
    final filtered = records.where((record) {
      final typeMatches = switch (filter) {
        TransactionFilter.all => true,
        TransactionFilter.sales => record.sale,
        TransactionFilter.purchases => !record.sale,
      };
      if (!typeMatches) return false;
      if (query.isEmpty) return true;
      return (record.partyName?.toLowerCase().contains(query) ?? false) ||
          record.lines.any((line) => line.name.toLowerCase().contains(query));
    }).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
          child: Column(
            children: [
              TextField(
                onChanged: (value) =>
                    ref.read(transactionQueryProvider.notifier).state = value,
                decoration: InputDecoration(
                  hintText: context.tr(
                    'ဖောက်သည်၊ ပေးသွင်းသူ၊ ပစ္စည်း ရှာရန်',
                    'Search customer, supplier or item',
                  ),
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<TransactionFilter>(
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    side: const WidgetStatePropertyAll(BorderSide.none),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(vertical: 14),
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? _green
                          : Theme.of(context).colorScheme.surfaceContainerHigh,
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  segments: [
                    ButtonSegment(
                      value: TransactionFilter.all,
                      label: Text(context.tr('အားလုံး', 'All')),
                    ),
                    ButtonSegment(
                      value: TransactionFilter.sales,
                      label: Text(context.tr('အရောင်း', 'Sales')),
                    ),
                    ButtonSegment(
                      value: TransactionFilter.purchases,
                      label: Text(context.tr('အဝယ်', 'Purchases')),
                    ),
                  ],
                  selected: {filter},
                  onSelectionChanged: withSelectionImpact(
                    (values) =>
                        ref.read(transactionFilterProvider.notifier).state =
                            values.first,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    context.tr(
                      'ကိုက်ညီသော မှတ်တမ်းမရှိပါ',
                      'No matching records',
                    ),
                  ),
                )
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 110),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => TransactionTile(record: filtered[i]),
                ),
        ),
      ],
    );
  }
}

class TransactionTile extends ConsumerWidget {
  const TransactionTile({super.key, required this.record});
  final TransactionRecord record;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: shape,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: shape,
          collapsedShape: shape,
          leading: Container(
            padding: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: Theme.of(context).colorScheme.primary),
              ),
            ),
            child: Text(DateFormat('HH:mm').format(record.createdAt.toLocal())),
          ),
          title: Text(
            record.sale
                ? context.tr('အရောင်း', 'Sales')
                : context.tr('အဝယ်', 'Purchases'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${context.ledgerDate(record.createdAt.toLocal())}${record.partyName == null ? '' : ' · ${record.partyName}'}',
          ),
          trailing: Text(
            '${NumberFormat('#,##0').format(record.total)} ${context.currency}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          children: record.lines
              .map(
                (line) => ListTile(
                  title: Text(line.name),
                  subtitle: Text(
                    '${line.quantity} × ${NumberFormat('#,##0').format(line.unitPrice)}',
                  ),
                  trailing: record.sale
                      ? TextButton(
                          onPressed: withLightImpact(
                            () => _return(context, ref, line),
                          ),
                          child: Text(context.tr('ပြန်အပ်', 'Return')),
                        )
                      : null,
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Future<void> _return(
    BuildContext context,
    WidgetRef ref,
    TransactionLine line,
  ) async {
    final repo = ref.read(repositoryProvider);
    if (repo is! HistoryRepository) return;
    try {
      await (repo as HistoryRepository).returnSaleItem(
        saleId: record.id,
        productId: line.productId,
        quantity: 1,
      );
      ref.invalidate(transactionHistoryProvider);
      ref.invalidate(shopProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('ပစ္စည်း ၁ ခု ပြန်အပ်ပြီးပါပြီ', '1 item returned'),
            ),
            backgroundColor: _green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppErrorMessage.from(e, english: context.english)),
          ),
        );
      }
    }
  }
}

class ExpenseEntrySheet extends StatefulWidget {
  const ExpenseEntrySheet({super.key});
  @override
  State<ExpenseEntrySheet> createState() => _ExpenseEntrySheetState();
}

class _ExpenseEntrySheetState extends State<ExpenseEntrySheet> {
  final title = TextEditingController();
  final amount = TextEditingController();
  final note = TextEditingController();
  var category = 'General';
  String? error;
  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(amount.text.trim()) ?? 0;
    if (title.text.trim().isEmpty || value <= 0) {
      setState(
        () => error = context.tr(
          'အကြောင်းအရာနှင့် ပမာဏ ထည့်ပါ',
          'Enter a title and amount',
        ),
      );
      return;
    }
    Navigator.pop(
      context,
      Expense(
        id: const Uuid().v4(),
        title: title.text.trim(),
        amount: value,
        category: category,
        note: note.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      4,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormHeading(
          title: context.tr('အသုံးစရိတ်အသစ်', 'New expense'),
          icon: Icons.receipt_long_outlined,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: title,
          autofocus: true,
          decoration: InputDecoration(
            labelText: context.tr('အကြောင်းအရာ', 'Title'),
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: category,
          decoration: InputDecoration(
            labelText: context.tr('အမျိုးအစား', 'Category'),
          ),
          items: [
            DropdownMenuItem(
              value: 'General',
              child: Text(context.tr('အထွေထွေ', 'General')),
            ),
            DropdownMenuItem(
              value: 'Rent',
              child: Text(context.tr('ဆိုင်ခန်းငှား', 'Rent')),
            ),
            DropdownMenuItem(
              value: 'Utility',
              child: Text(context.tr('မီး/ရေ', 'Utilities')),
            ),
            DropdownMenuItem(
              value: 'Transport',
              child: Text(context.tr('သယ်ယူပို့ဆောင်ရေး', 'Transport')),
            ),
            DropdownMenuItem(
              value: 'Salary',
              child: Text(context.tr('လစာ', 'Salary')),
            ),
          ],
          onChanged: (value) => setState(() => category = value ?? 'General'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: amount,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.tr('ပမာဏ', 'Amount'),
            prefixText: '${context.currency} ',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: note,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: context.tr('မှတ်ချက်', 'Note'),
          ),
        ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: withLightImpact(_submit),
          child: Text(context.tr('သိမ်းမည်', 'Save')),
        ),
      ],
    ),
  );
}
