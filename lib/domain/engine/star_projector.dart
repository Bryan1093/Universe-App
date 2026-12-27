import 'dart:math';

import '../models/star_data.dart';

class ProjectedStar {
  const ProjectedStar({
    required this.x,
    required this.y,
    required this.visible,
    required this.depth,
  });

  final double x;
  final double y;
  final bool visible;
  final double depth;
}

class StarProjector {
  const StarProjector._();

  static ProjectedStar project(
    StarEntry star, {
    required double yawRad,
    required double pitchRad,
    required double fovRad,
    required double width,
    required double height,
  }) {
    final raRad = (star.raHours / 24.0) * 2.0 * pi;
    final decRad = star.decDeg * pi / 180.0;

    // Unit sphere coordinates
    final cosDec = cos(decRad);
    final sx = cosDec * cos(raRad);
    final sy = sin(decRad);
    final sz = cosDec * sin(raRad);

    // Rotate around Y (yaw)
    final cosYaw = cos(yawRad);
    final sinYaw = sin(yawRad);
    final rx = sx * cosYaw - sz * sinYaw;
    final rz1 = sx * sinYaw + sz * cosYaw;

    // Rotate around X (pitch)
    final cosPitch = cos(pitchRad);
    final sinPitch = sin(pitchRad);
    final ry = sy * cosPitch - rz1 * sinPitch;
    final rz = sy * sinPitch + rz1 * cosPitch;

    // Camera looks toward +Z
    if (rz <= 0.05) {
      return ProjectedStar(x: 0, y: 0, visible: false, depth: rz);
    }

    final focal = (min(width, height) * 0.5) / tan(fovRad * 0.5);
    final px = width * 0.5 + (rx / rz) * focal;
    final py = height * 0.5 - (ry / rz) * focal;

    final inBounds = px >= -40 && px <= width + 40 && py >= -40 && py <= height + 40;
    return ProjectedStar(
      x: px,
      y: py,
      visible: inBounds,
      depth: rz,
    );
  }
}
