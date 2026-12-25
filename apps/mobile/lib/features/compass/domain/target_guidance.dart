import '../../orientation/domain/orientation_models.dart';

enum GuidanceStatus { active, aligned, belowHorizon, nearZenith, solarBlocked }

class TargetGuidance {
  const TargetGuidance({
    required this.status,
    required this.angularSeparationDegrees,
    required this.azimuthDeltaDegrees,
    required this.elevationDeltaDegrees,
  });

  final GuidanceStatus status;
  final double angularSeparationDegrees;
  final double azimuthDeltaDegrees;
  final double elevationDeltaDegrees;
}

class TargetGuidanceCalculator {
  const TargetGuidanceCalculator({this.solarExclusionDegrees = 15});

  final double solarExclusionDegrees;

  TargetGuidance calculate({
    required PhysicalOrientation orientation,
    required double targetAzimuthDegrees,
    required double targetElevationDegrees,
    required bool targetIsSun,
    required double separationFromSunDegrees,
  }) {
    final separation = OrientationMath.angularSeparation(
      azimuthA: orientation.azimuthDegrees,
      elevationA: orientation.elevationDegrees,
      azimuthB: targetAzimuthDegrees,
      elevationB: targetElevationDegrees,
    );
    final azimuthDelta = OrientationMath.signedAngularDelta(
      orientation.azimuthDegrees,
      targetAzimuthDegrees,
    );
    final elevationDelta =
        targetElevationDegrees - orientation.elevationDegrees;
    final status =
        targetIsSun || separationFromSunDegrees < solarExclusionDegrees
        ? GuidanceStatus.solarBlocked
        : targetElevationDegrees < 0
        ? GuidanceStatus.belowHorizon
        : targetElevationDegrees > 80
        ? GuidanceStatus.nearZenith
        : separation <= 5 && orientation.quality == OrientationQuality.available
        ? GuidanceStatus.aligned
        : GuidanceStatus.active;
    return TargetGuidance(
      status: status,
      angularSeparationDegrees: separation,
      azimuthDeltaDegrees: azimuthDelta,
      elevationDeltaDegrees: elevationDelta,
    );
  }
}
