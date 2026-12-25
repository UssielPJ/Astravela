import 'package:astravela/features/compass/domain/target_guidance.dart';
import 'package:astravela/features/orientation/domain/orientation_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final at = DateTime.utc(2026, 12, 24, 6);

  RawOrientationReading reading({
    required double east,
    required double north,
    required double up,
    int accuracy = 3,
  }) => RawOrientationReading(
    east: east,
    magneticNorth: north,
    up: up,
    timestampUtc: at,
    sensorAccuracy: accuracy,
    source: 'fixture',
  );

  test('rear sight vector resolves magnetic azimuth and elevation', () {
    final north = OrientationMath.resolve(
      reading(east: 0, north: 1, up: 0),
      eastPositiveDeclinationDegrees: null,
      now: at,
    );
    final eastUp = OrientationMath.resolve(
      reading(east: 1, north: 0, up: 1),
      eastPositiveDeclinationDegrees: null,
      now: at,
    );
    expect(north.azimuthDegrees, closeTo(0, 1e-10));
    expect(north.reference, OrientationNorthReference.magnetic);
    expect(eastUp.azimuthDegrees, closeTo(90, 1e-10));
    expect(eastUp.elevationDegrees, closeTo(45, 1e-10));
  });

  test('known Android matrices map device -Z to world directions', () {
    expect(
      OrientationMath.rearSightFromRotationMatrix(const [
        1,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        1,
      ]),
      (0, 0, -1),
    );
    expect(
      OrientationMath.rearSightFromRotationMatrix(const [
        1,
        0,
        0,
        0,
        0,
        -1,
        0,
        1,
        0,
      ]),
      (0, 1, 0),
    );
    expect(
      OrientationMath.rearSightFromRotationMatrix(const [
        0,
        0,
        -1,
        0,
        1,
        0,
        1,
        0,
        0,
      ]),
      (1, 0, 0),
    );
  });

  test('east-positive declination is applied exactly once', () {
    final result = OrientationMath.resolve(
      reading(east: 0, north: 1, up: 0),
      eastPositiveDeclinationDegrees: 8.5,
      now: at,
    );
    expect(result.azimuthDegrees, 8.5);
    expect(result.declinationDegrees, 8.5);
    expect(result.reference, OrientationNorthReference.trueNorth);
  });

  test('screen-up vector preserves lateral roll independently of sight', () {
    final level = OrientationMath.resolve(
      RawOrientationReading(
        east: 0,
        magneticNorth: 1,
        up: 0,
        screenUpEast: 0,
        screenUpMagneticNorth: 0,
        screenUpWorldUp: 1,
        timestampUtc: at,
        sensorAccuracy: 3,
        source: 'portrait',
      ),
      eastPositiveDeclinationDegrees: 0,
      now: at,
    );
    final quarterTurn = OrientationMath.resolve(
      RawOrientationReading(
        east: 0,
        magneticNorth: 1,
        up: 0,
        screenUpEast: 1,
        screenUpMagneticNorth: 0,
        screenUpWorldUp: 0,
        timestampUtc: at,
        sensorAccuracy: 3,
        source: 'landscape',
      ),
      eastPositiveDeclinationDegrees: 0,
      now: at,
    );
    expect(level.rollDegrees, closeTo(0, 1e-9));
    expect(quarterTurn.rollDegrees, closeTo(90, 1e-9));
  });

  test('circular deltas cross north through the shortest direction', () {
    expect(OrientationMath.signedAngularDelta(350, 10), 20);
    expect(OrientationMath.signedAngularDelta(10, 350), -20);
  });

  test('direction slerp is stable across a quarter turn', () {
    final result = OrientationMath.slerpDirection(
      reading(east: 0, north: 1, up: 0),
      reading(east: 1, north: 0, up: 0),
      .5,
    );
    final orientation = OrientationMath.resolve(
      result,
      eastPositiveDeclinationDegrees: null,
      now: at,
    );
    expect(orientation.azimuthDegrees, closeTo(45, 1e-9));
  });

  test('age and Android accuracy produce honest quality states', () {
    final stale = OrientationMath.resolve(
      reading(east: 0, north: 1, up: 0),
      eastPositiveDeclinationDegrees: 0,
      now: at.add(const Duration(seconds: 3)),
    );
    final unreliable = OrientationMath.resolve(
      reading(east: 0, north: 1, up: 0, accuracy: 0),
      eastPositiveDeclinationDegrees: 0,
      now: at,
    );
    expect(stale.quality, OrientationQuality.stale);
    expect(unreliable.quality, OrientationQuality.magneticInterference);
  });

  test('guidance uses 3D separation and handles zenith', () {
    final orientation = PhysicalOrientation(
      azimuthDegrees: 0,
      elevationDegrees: 70,
      reference: OrientationNorthReference.trueNorth,
      quality: OrientationQuality.available,
      timestampUtc: at,
      source: 'fixture',
    );
    final result = const TargetGuidanceCalculator().calculate(
      orientation: orientation,
      targetAzimuthDegrees: 180,
      targetElevationDegrees: 85,
      targetIsSun: false,
      separationFromSunDegrees: 90,
    );
    expect(result.status, GuidanceStatus.nearZenith);
    expect(result.angularSeparationDegrees, closeTo(25, .001));
  });

  test('guidance blocks the Sun, nearby targets and below-horizon targets', () {
    final orientation = PhysicalOrientation(
      azimuthDegrees: 90,
      elevationDegrees: 20,
      reference: OrientationNorthReference.trueNorth,
      quality: OrientationQuality.available,
      timestampUtc: at,
      source: 'fixture',
    );
    const calculator = TargetGuidanceCalculator();
    expect(
      calculator
          .calculate(
            orientation: orientation,
            targetAzimuthDegrees: 90,
            targetElevationDegrees: 20,
            targetIsSun: true,
            separationFromSunDegrees: 0,
          )
          .status,
      GuidanceStatus.solarBlocked,
    );
    expect(
      calculator
          .calculate(
            orientation: orientation,
            targetAzimuthDegrees: 100,
            targetElevationDegrees: 10,
            targetIsSun: false,
            separationFromSunDegrees: 10,
          )
          .status,
      GuidanceStatus.solarBlocked,
    );
    expect(
      calculator
          .calculate(
            orientation: orientation,
            targetAzimuthDegrees: 90,
            targetElevationDegrees: -1,
            targetIsSun: false,
            separationFromSunDegrees: 90,
          )
          .status,
      GuidanceStatus.belowHorizon,
    );
  });
}
