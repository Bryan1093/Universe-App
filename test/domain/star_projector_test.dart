import 'package:astralis_cosmos/domain/engine/star_projector.dart';
import 'package:astralis_cosmos/domain/models/star_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StarProjector projects star in front of camera and hides star behind', () {
    const starFront = StarEntry(
      id: 's1',
      name: 'TestFront',
      constellation: 'Orión',
      raHours: 6.0, // pi/2 rad -> +Z when yaw=0
      decDeg: 0.0,
      magnitude: 1.0,
      spectralType: 'A0V',
      colorHex: '#FFFFFF',
      distanceLy: 10,
      fact: 'Fact',
    );

    const starBack = StarEntry(
      id: 's2',
      name: 'TestBack',
      constellation: 'Orión',
      raHours: 18.0, // 3*pi/2 rad -> -Z when yaw=0
      decDeg: 0.0,
      magnitude: 1.0,
      spectralType: 'A0V',
      colorHex: '#FFFFFF',
      distanceLy: 10,
      fact: 'Fact',
    );

    final front = StarProjector.project(
      starFront,
      yawRad: 0.0,
      pitchRad: 0.0,
      fovRad: 1.15,
      width: 400,
      height: 400,
    );
    expect(front.visible, isTrue);
    expect(front.x, closeTo(200, 1.0));
    expect(front.y, closeTo(200, 1.0));

    final back = StarProjector.project(
      starBack,
      yawRad: 0.0,
      pitchRad: 0.0,
      fovRad: 1.15,
      width: 400,
      height: 400,
    );
    expect(back.visible, isFalse);
  });
}
