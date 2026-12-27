import 'package:astralis_cosmos/domain/engine/physics_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('weightOnObject scales weight by surface gravity', () {
    expect(PhysicsCalculator.weightOnObject(70, 0.38), closeTo(26.6, 1e-4));
    expect(PhysicsCalculator.weightOnObject(70, 2.53), closeTo(177.1, 1e-4));
  });

  test('travelTimeYears computes light-speed travel accurately', () {
    final years = PhysicsCalculator.travelTimeYears(10.0, 1079252848.8);
    expect(years, closeTo(10.0, 0.05));
    expect(PhysicsCalculator.formatDurationYears(years), '10.0 años');
  });

  test('scientific Spanish formatters avoid K and mg ambiguity', () {
    expect(PhysicsCalculator.formatTemperature(600000), '600 mil °C');
    expect(PhysicsCalculator.formatTemperature(600000).contains('K'), isFalse);
    expect(
      PhysicsCalculator.formatGravity(200000000000),
      '200 mil millones × Tierra',
    );
    expect(PhysicsCalculator.formatRadius(0.0025), '~15.9 km');
    expect(
      PhysicsCalculator.formatIsoDateEs('2022-07-12T00:00:00Z'),
      '12 jul 2022',
    );
    expect(PhysicsCalculator.lightEmittedYear(83, currentYear: 2026), 'Año 1943');
  });
}
