import 'package:sai_mate/core/ledger_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sai_mate/core/entry_type.dart';
import 'package:sai_mate/presentation/dashboard/dashboard_page.dart';
import 'package:sai_mate/presentation/catalog/catalog_pages.dart';
import 'package:sai_mate/presentation/entry/entry_sheet.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/advanced_reports_page.dart';
import 'package:sai_mate/presentation/press_feedback.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final Set<int> _builtTabs = {0};

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(tabProvider);
    _builtTabs.add(tab);

    ref.listen<bool>(isOnlineProvider, (previous, connected) {
      if (connected && previous == false) {
        ref.invalidate(shopProvider);
        ref.invalidate(transactionHistoryProvider);
      }
    });
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: tab,
            children: List.generate(4, (index) {
              if (!_builtTabs.contains(index)) return const SizedBox.shrink();
              return switch (index) {
                0 => const DashboardPage(),
                1 => const InventoryPage(),
                2 => const CustomersPage(),
                _ => const AdvancedReportsPage(),
              };
            }),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(38),
          ),
          clipBehavior: Clip.antiAlias,
          child: NavigationBar(
            height: 58,
            elevation: 0,
            backgroundColor: Colors.transparent,
            indicatorColor: Colors.transparent,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,

            selectedIndex: tab < 2 ? tab : tab + 1,
            onDestinationSelected: (destination) => withLightImpact(() {
              if (destination == 2) {
                showEntrySheet(context, EntryType.sale);
                return;
              }
              ref.read(searchProvider.notifier).state = '';
              ref.read(tabProvider.notifier).state = destination < 2
                  ? destination
                  : destination - 1;
            })!(),
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: context.tr('ပင်မ', 'Home'),
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: context.tr('ပစ္စည်း', 'Stock'),
              ),
              NavigationDestination(
                icon: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xffb51d19),
                      borderRadius: BorderRadius.all(Radius.circular(24)),
                    ),
                    child: SizedBox(
                      width: 72,
                      height: 42,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 19,
                                ),
                                Text(
                                  context.tr('အရောင်း', 'Sale'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                label: context.tr('အရောင်း', 'Sale'),
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: context.tr('ဖောက်သည်', 'Customers'),
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: context.tr('အစီရင်ခံစာ', 'Reports'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
