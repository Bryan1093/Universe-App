import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/cosmos_colors.dart';

class StarfieldBackground extends StatelessWidget {
  const StarfieldBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(
          child: CustomPaint(
            painter: _DeepSpacePainter(),
          ),
        ),
        child,
      ],
    );
  }
}

class _DeepSpacePainter extends CustomPainter {
  const _DeepSpacePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Deep void gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF04060C),
          Color(0xFF060A15),
          Color(0xFF04060C),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle nebula glow top-right and bottom-left
    final nebulaGold = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.7),
        radius: 0.9,
        colors: [
          CosmosColors.jwstGold.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, nebulaGold);

    final nebulaCyan = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.8, 0.75),
        radius: 0.95,
        colors: [
          CosmosColors.pulsarCyan.withValues(alpha: 0.07),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, nebulaCyan);

    // Deterministic spectral stars
    final rng = Random(2026);
    const palette = [
      Colors.white,
      Color(0xFFCAE9FF),
      Color(0xFFFFE599),
      Color(0xFFFFB36B),
    ];
    for (var i = 0; i < 85; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final radius = 0.5 + rng.nextDouble() * 1.15;
      final alpha = 0.25 + rng.nextDouble() * 0.65;
      final color = palette[i % palette.length].withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
