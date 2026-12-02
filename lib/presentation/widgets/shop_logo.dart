import 'dart:math' as math;

import 'package:flutter/material.dart';

class SaiMateLogo extends StatefulWidget {
  const SaiMateLogo({super.key});

  @override
  State<SaiMateLogo> createState() => _SaiMateLogoState();
}

class _SaiMateLogoState extends State<SaiMateLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation;

  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final wave = math.sin(animation.value * math.pi * 2);
        return Transform.translate(
          offset: Offset(0, wave * 1.8),
          child: Transform.scale(
            scale: 1 + (wave * .018),
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: ClipOval(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.inventory_2_rounded,
                      color: Colors.white,
                      size: 29,
                    ),
                    Positioned(
                      right: 7,
                      top: 6,
                      child: Transform.rotate(
                        angle: animation.value * math.pi * 2,
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFFFFC18B),
                          size: 13,
                        ),
                      ),
                    ),
                    const Positioned(
                      bottom: 3,
                      child: Text(
                        'SAI MATE',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: null,
                          fontSize: 5.7,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
