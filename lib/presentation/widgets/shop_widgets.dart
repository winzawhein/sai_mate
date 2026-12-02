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
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
      decoration: BoxDecoration(
        color: appRaisedSurface(context),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), offset: Offset(4, 5)),
        ],
      ),
      child: child,
    ),
  );
}
