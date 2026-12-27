import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/models/cosmic_object.dart';
import '../theme/cosmos_colors.dart';

class CosmicRenderArt extends StatelessWidget {
  const CosmicRenderArt({
    super.key,
    required this.category,
    required this.accentColor,
    required this.seedKey,
    this.height = 140,
  });

  final CosmicCategory category;
  final Color accentColor;
  final String seedKey;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _CosmicArtPainter(
            category: category,
            accentColor: accentColor,
            seedKey: seedKey,
          ),
        ),
      ),
    );
  }
}

class _CosmicArtPainter extends CustomPainter {
  const _CosmicArtPainter({
    required this.category,
    required this.accentColor,
    required this.seedKey,
  });

  final CosmicCategory category;
  final Color accentColor;
  final String seedKey;

  @override
  void paint(Canvas canvas, Size size) {
    final seed = seedKey.codeUnits.fold<int>(7, (a, b) => a * 31 + b);
    final rng = Random(seed);
    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Base cosmic gradient
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [
            accentColor.withValues(alpha: 0.22),
            CosmosColors.deepVoid,
          ],
        ).createShader(Offset.zero & size),
    );

    // Background stars
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
    for (var i = 0; i < 24; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        0.5 + rng.nextDouble() * 1.1,
        starPaint,
      );
    }

    switch (category) {
      case CosmicCategory.blackHole:
        // Accretion disk glow
        canvas.drawOval(
          Rect.fromCenter(
            center: center,
            width: size.height * 1.35,
            height: size.height * 0.34,
          ),
          Paint()
            ..color = accentColor.withValues(alpha: 0.42)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6,
        );
        // Photon ring
        canvas.drawCircle(
          center,
          size.height * 0.24,
          Paint()
            ..color = CosmosColors.jwstGold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
        // Event horizon void
        canvas.drawCircle(
          center,
          size.height * 0.21,
          Paint()..color = Colors.black,
        );
      case CosmicCategory.pulsar:
        // Polar jets
        final jetPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              accentColor.withValues(alpha: 0.8),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCenter(center: center, width: 14, height: size.height),
          );
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(-0.42);
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: 5,
            height: size.height * 0.95,
          ),
          jetPaint,
        );
        // Magnetic field loops
        final loopPaint = Paint()
          ..color = accentColor.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4;
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(-26, 0),
            width: 44,
            height: size.height * 0.55,
          ),
          loopPaint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(26, 0),
            width: 44,
            height: size.height * 0.55,
          ),
          loopPaint,
        );
        canvas.restore();
        canvas.drawCircle(center, 9, Paint()..color = Colors.white);
      case CosmicCategory.exoplanet:
        final r = size.height * 0.28;
        canvas.drawCircle(
          center,
          r * 1.18,
          Paint()..color = accentColor.withValues(alpha: 0.16),
        );
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accentColor, const Color(0xFF0A0E1A)],
            ).createShader(Rect.fromCircle(center: center, radius: r)),
        );
        canvas.drawOval(
          Rect.fromCenter(center: center, width: r * 3.1, height: r * 0.72),
          Paint()
            ..color = CosmosColors.jwstGold.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      case CosmicCategory.nebula:
        for (var i = 0; i < 4; i++) {
          final offset = Offset(
            center.dx + (i - 1.5) * 26,
            center.dy + (i.isEven ? -8 : 10),
          );
          final radius = size.height * (0.28 + (i % 2) * 0.12);
          canvas.drawCircle(
            offset,
            radius,
            Paint()
              ..color = (i.isEven ? accentColor : CosmosColors.pulsarCyan)
                  .withValues(alpha: 0.18),
          );
        }
      case CosmicCategory.mission:
        // JWST-inspired hexagonal mirror array
        final hexR = size.height * 0.13;
        final offsets = [
          Offset.zero,
          Offset(0, -hexR * 1.8),
          Offset(0, hexR * 1.8),
          Offset(hexR * 1.56, -hexR * 0.9),
          Offset(hexR * 1.56, hexR * 0.9),
          Offset(-hexR * 1.56, -hexR * 0.9),
          Offset(-hexR * 1.56, hexR * 0.9),
        ];
        final hexPaint = Paint()
          ..color = CosmosColors.jwstGold.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        final fillPaint = Paint()
          ..color = CosmosColors.jwstGold.withValues(alpha: 0.20);
        for (final off in offsets) {
          final path = _hexPath(center + off, hexR * 0.86);
          canvas.drawPath(path, fillPaint);
          canvas.drawPath(path, hexPaint);
        }
    }
  }

  Path _hexPath(Offset c, double r) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (pi / 3) * i;
      final pt = Offset(c.dx + r * cos(angle), c.dy + r * sin(angle));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _CosmicArtPainter oldDelegate) {
    return oldDelegate.category != category ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.seedKey != seedKey;
  }
}
