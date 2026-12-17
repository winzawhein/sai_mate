import 'package:flutter/material.dart';

const ledgerRed = Color(0xffb51d19);
const paper = Color(0xfffff7ea);
const blush = Color(0xfff9e5d8);
const gold = Color(0xfffcf2d0);
const muted = Color(0xff655950);
const accent = ledgerRed;
const green = Color(0xff006454);
const orange = Color(0xff995411);
const red = Color(0xffcc3930);
const line = Color(0xffcebcaa);
const coral = Color(0xffff7265);

Color appSurface(BuildContext context) => Theme.of(context).colorScheme.surface;
Color appCardColor(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerHigh;
Color appLineColor(BuildContext context) =>
    Theme.of(context).colorScheme.outlineVariant;
Color appRaisedSurface(BuildContext context) => appCardColor(context);

BoxDecoration shopPanel(BuildContext context, {double radius = 12}) =>
    BoxDecoration(
      color: appCardColor(context),
      border: Border.all(color: appLineColor(context), width: .75),
      borderRadius: BorderRadius.circular(radius),
    );

BoxDecoration get summaryPanel => BoxDecoration(
  borderRadius: BorderRadius.circular(12),
  gradient: LinearGradient(
    colors: [ledgerRed, const Color(0xff862019)],
    end: Alignment.bottomRight,
  ),
);
