import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sai_mate/core/app_style.dart';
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
    final colors = Theme.of(context).colorScheme;
    ref.listen<bool>(isOnlineProvider, (previous, connected) {
      if (connected && previous == false) {
        ref.invalidate(shopProvider);
        ref.invalidate(transactionHistoryProvider);
      }
    });
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: colors.surface)),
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
      floatingActionButton: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFD447), Color(0xFFA5EF55)],
          ),
          boxShadow: [
            BoxShadow(color: Color(0xFF242014), offset: Offset(7, 7)),
          ],
        ),
        child: FloatingActionButton(
          tooltip: 'ရောင်းမည်',
          onPressed: withLightImpact(
            () => showEntrySheet(context, EntryType.sale),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFF242014),
          elevation: 0,
          highlightElevation: 0,
          shape: const CircleBorder(),
          child: const Icon(Icons.point_of_sale_rounded, size: 27),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        child: RepaintBoundary(
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF242426)
                  : Colors.white,
              borderRadius: BorderRadius.circular(40),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 16,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                AppNavItem(
                  current: tab,
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'ပင်မ',
                ),
                AppNavItem(
                  current: tab,
                  index: 1,
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2,
                  label: 'ပစ္စည်း',
                ),
                AppNavItem(
                  current: tab,
                  index: 2,
                  icon: Icons.people_outline,
                  activeIcon: Icons.people,
                  label: 'ဖောက်သည်',
                ),
                AppNavItem(
                  current: tab,
                  index: 3,
                  icon: Icons.donut_large_outlined,
                  activeIcon: Icons.donut_large,
                  label: 'အစီရင်ခံစာ',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppNavItem extends ConsumerWidget {
  const AppNavItem({
    super.key,
    required this.current,
    required this.index,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
  final int current, index;
  final IconData icon, activeIcon;
  final String label;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = current == index;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: withLightImpact(() {
            ref.read(searchProvider.notifier).state = '';
            ref.read(tabProvider.notifier).state = index;
          }),
          radius: 32,
          child: Tooltip(
            message: label,
            child: Center(
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? (dark ? accent : Colors.black)
                      : Colors.transparent,
                ),
                child: Icon(
                  selected ? activeIcon : icon,
                  color: selected
                      ? (dark ? ink : Colors.white)
                      : const Color(0xFF96999B),
                  size: 25,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
