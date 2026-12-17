import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Vector stationery details scale independently of screen density.
class LedgerSeal extends StatelessWidget {
  const LedgerSeal({super.key, this.size = 26});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _Ink(Theme.of(context).colorScheme.primary, true),
  );
}

class Blossom extends StatelessWidget {
  const Blossom({super.key, this.width = 84});
  final double width;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: Size(width, width * .64),
      painter: _Ink(Theme.of(context).colorScheme.primary, false),
    ),
  );
}

class _Ink extends CustomPainter {
  _Ink(this.color, this.seal);
  final Color color;
  final bool seal;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void flower(double x, double y, double r) {
      c.save();
      c.translate(x, y);
      c.scale(r / 40);
      p.strokeWidth = seal ? 5 : 4;
      for (int i = 0; i < 5; i++) {
        c.drawPath(
          Path()
            ..moveTo(0, -6)
            ..cubicTo(-28, -25, -6, -46, 0, -34)
            ..cubicTo(9, -46, 26, -23, 0, -6),
          p,
        );
        c.drawLine(const Offset(0, -9), const Offset(0, -20), p);
        c.rotate(2 * math.pi / 5);
      }
      c.drawCircle(Offset.zero, 5, p);
      c.restore();
    }

    if (seal) {
      p.strokeWidth = 6;
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(4, 4, 92, 92),
          const Radius.circular(12),
        ),
        p,
      );
      flower(50, 50, 42);
    } else {
      p.strokeWidth = 1.6;
      c.drawPath(
        Path()
          ..moveTo(100, 3)
          ..quadraticBezierTo(60, 31, 3, 53)
          ..moveTo(72, 20)
          ..lineTo(45, 13)
          ..moveTo(83, 15)
          ..quadraticBezierTo(77, 36, 55, 60)
          ..moveTo(47, 34)
          ..lineTo(25, 28),
        p,
      );
      flower(76, 17, 9);
      flower(47, 14, 7);
      flower(47, 34, 10);
      flower(64, 48, 7);
      flower(23, 45, 5);
      flower(90, 7, 5);
      p.style = PaintingStyle.fill;
      for (final o in const [
        Offset(26, 28),
        Offset(56, 60),
        Offset(36, 11),
        Offset(56, 27),
        Offset(84, 33),
        Offset(18, 37),
        Offset(70, 5),
      ]) {
        c.drawCircle(o, 1.8, p);
      }
    }
  }

  @override
  bool shouldRepaint(_Ink old) => old.color != color || old.seal != seal;
}

class LedgerBrand extends StatelessWidget {
  const LedgerBrand({super.key, this.action});
  final Widget? action;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        const LedgerSeal(),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Sai Mate',
            style: TextStyle(
              fontFamily: 'serif',
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        ?action,
      ],
    ),
  );
}

class DoubleRule extends StatelessWidget {
  const DoubleRule({super.key});
  @override
  Widget build(BuildContext context) {
    final rule = Divider(
      height: 3,
      thickness: .8,
      color: Theme.of(context).colorScheme.primary,
    );
    return Column(mainAxisSize: MainAxisSize.min, children: [rule, rule]);
  }
}

class LedgerBarRule extends StatelessWidget implements PreferredSizeWidget {
  const LedgerBarRule({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(32);
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 18),
    child: Row(
      children: [
        LedgerSeal(size: 19),
        SizedBox(width: 7),
        Text('Sai Mate', style: TextStyle(fontWeight: FontWeight.bold)),
        Expanded(child: Divider(indent: 12)),
        Blossom(width: 46),
      ],
    ),
  );
}
