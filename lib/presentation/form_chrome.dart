import 'package:sai_mate/core/ledger_language.dart';

import 'widgets/shop_widgets.dart';
import 'press_feedback.dart';

import 'package:flutter/material.dart';

class FormHeading extends StatelessWidget {
  const FormHeading({super.key, required this.title, required this.icon});
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: LedgerHeader(
      title: title,
      icon: icon,
      action: IconButton(
        tooltip: context.tr('ပိတ်မည်', 'Close'),
        onPressed: withLightImpact(() => Navigator.maybePop(context)),
        icon: const Icon(Icons.close_rounded),
      ),
    ),
  );
}

class CartEmptyState extends StatelessWidget {
  const CartEmptyState({super.key, required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 38,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

SegmentedButtonThemeData formSegments(bool dark) => SegmentedButtonThemeData(
  style: ButtonStyle(
    side: const WidgetStatePropertyAll(BorderSide.none),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? const Color(0xffb51d19)
          : dark
          ? const Color(0xff222221)
          : const Color(0xffffffff),
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? Colors.white
          : dark
          ? const Color(0xfff9e5d8)
          : const Color(0xffb51d19),
    ),
  ),
);
