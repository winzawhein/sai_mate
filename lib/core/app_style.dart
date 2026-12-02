import 'package:flutter/material.dart';

const ink = Color(0xFF18212B);
const muted = Color(0xFF71808B);
const cream = Colors.white;
const accent = Color(0xFFA5EF55);
const green = Color(0xFF44A21F);
const mint = Color(0xFFE4F4DE);
const orange = Color(0xFFFFEA4D);
const line = Color(0xFFE9EBE5);
const red = Color(0xFFE96C66);

Color appSurface(BuildContext context) => Theme.of(context).colorScheme.surface;
Color appCardColor(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerHigh;
Color appLineColor(BuildContext context) =>
    Theme.of(context).colorScheme.outlineVariant.withValues(alpha: .65);
Color appRaisedSurface(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF1F1F21)
    : const Color(0xFFF5F6F5);
