import 'package:sai_mate/presentation/widgets/ledger_art.dart';
import 'package:flutter/material.dart';
import 'package:sai_mate/core/app_style.dart';
import 'package:sai_mate/presentation/press_feedback.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (action != null)
        InkWell(
          onTap: withLightImpact(onTap),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Text(
              action!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
    ],
  );
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      margin: const EdgeInsets.only(bottom: 5, right: 4),
      decoration: shopPanel(context),
      child: child,
    ),
  );
}

class LedgerHeader extends StatelessWidget {
  const LedgerHeader({
    super.key,
    required this.title,
    required this.icon,
    this.action,
  });
  final String title;
  final IconData icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      LedgerBrand(action: action),
      Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(right: 0, child: Blossom(width: 56)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const Divider(height: 10),
    ],
  );
}
