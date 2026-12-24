import 'dart:math' as math;

class SkyDirection {
  const SkyDirection({
    required this.azimuthDegrees,
    required this.elevationDegrees,
  });

  final double azimuthDegrees;
  final double elevationDegrees;
}

class ProjectionPoint {
  const ProjectionPoint({required this.xNormalized, required this.yNormalized});

  final double xNormalized;
  final double yNormalized;
}

class SkyCamera {
  const SkyCamera({
    this.azimuthDegrees = 180,
    this.elevationDegrees = 35,
    this.fieldOfViewDegrees = 90,
  });

  final double azimuthDegrees;
  final double elevationDegrees;
  final double fieldOfViewDegrees;

  SkyCamera copyWith({
    double? azimuthDegrees,
    double? elevationDegrees,
    double? fieldOfViewDegrees,
  }) => SkyCamera(
    azimuthDegrees: _normalize(azimuthDegrees ?? this.azimuthDegrees),
    elevationDegrees: (elevationDegrees ?? this.elevationDegrees).clamp(
      -89,
      89,
    ),
    fieldOfViewDegrees: (fieldOfViewDegrees ?? this.fieldOfViewDegrees).clamp(
      20,
      120,
    ),
  );

  static double _normalize(double value) {
    final result = value % 360;
    return result < 0 ? result + 360 : result;
  }
}

class PerspectiveSkyProjection {
  const PerspectiveSkyProjection();

  ProjectionPoint? project({
    required SkyDirection direction,
    required SkyCamera camera,
    required double aspectRatio,
  }) {
    final basis = _basis(camera);
    final vector = _vector(direction);
    final depth = _dot(vector, basis.forward);
    if (depth <= 0) return null;
    final verticalTan = math.tan(_rad(camera.fieldOfViewDegrees / 2));
    final horizontalTan = verticalTan * aspectRatio;
    final x = _dot(vector, basis.right) / (depth * horizontalTan);
    final y = -_dot(vector, basis.up) / (depth * verticalTan);
    if (!x.isFinite || !y.isFinite || x.abs() > 1 || y.abs() > 1) return null;
    return ProjectionPoint(xNormalized: x, yNormalized: y);
  }

  SkyDirection unproject({
    required ProjectionPoint point,
    required SkyCamera camera,
    required double aspectRatio,
  }) {
    final basis = _basis(camera);
    final verticalTan = math.tan(_rad(camera.fieldOfViewDegrees / 2));
    final horizontalTan = verticalTan * aspectRatio;
    final vector = _normalizeVector((
      x:
          basis.forward.x +
          basis.right.x * point.xNormalized * horizontalTan -
          basis.up.x * point.yNormalized * verticalTan,
      y:
          basis.forward.y +
          basis.right.y * point.xNormalized * horizontalTan -
          basis.up.y * point.yNormalized * verticalTan,
      z:
          basis.forward.z +
          basis.right.z * point.xNormalized * horizontalTan -
          basis.up.z * point.yNormalized * verticalTan,
    ));
    final azimuth = math.atan2(vector.x, vector.z) * 180 / math.pi;
    return SkyDirection(
      azimuthDegrees: SkyCamera._normalize(azimuth),
      elevationDegrees: math.asin(vector.y.clamp(-1, 1)) * 180 / math.pi,
    );
  }

  ({_Vector forward, _Vector right, _Vector up}) _basis(SkyCamera camera) {
    final forward = _vector(
      SkyDirection(
        azimuthDegrees: camera.azimuthDegrees,
        elevationDegrees: camera.elevationDegrees,
      ),
    );
    final worldUp = (x: 0.0, y: 1.0, z: 0.0);
    var right = _cross(worldUp, forward);
    if (_length(right) < 1e-8) {
      right = _vector(
        SkyDirection(
          azimuthDegrees: camera.azimuthDegrees + 90,
          elevationDegrees: 0,
        ),
      );
    }
    right = _normalizeVector(right);
    final up = _normalizeVector(_cross(forward, right));
    return (forward: forward, right: right, up: up);
  }

  _Vector _vector(SkyDirection direction) {
    final azimuth = _rad(direction.azimuthDegrees);
    final elevation = _rad(direction.elevationDegrees);
    final cosElevation = math.cos(elevation);
    return (
      x: cosElevation * math.sin(azimuth),
      y: math.sin(elevation),
      z: cosElevation * math.cos(azimuth),
    );
  }

  static double _rad(double degrees) => degrees * math.pi / 180;
  static double _dot(_Vector a, _Vector b) => a.x * b.x + a.y * b.y + a.z * b.z;
  static _Vector _cross(_Vector a, _Vector b) => (
    x: a.y * b.z - a.z * b.y,
    y: a.z * b.x - a.x * b.z,
    z: a.x * b.y - a.y * b.x,
  );
  static double _length(_Vector value) => math.sqrt(_dot(value, value));
  static _Vector _normalizeVector(_Vector value) {
    final length = _length(value);
    return (x: value.x / length, y: value.y / length, z: value.z / length);
  }
}

typedef _Vector = ({double x, double y, double z});

abstract interface class ExternalOrientationSource {
  Stream<ExternalOrientationReading> get readings;
}

class ExternalOrientationReading {
  const ExternalOrientationReading({
    required this.azimuthDegrees,
    required this.elevationDegrees,
    required this.reference,
    required this.accuracyDegrees,
  });

  final double azimuthDegrees;
  final double elevationDegrees;
  final OrientationNorthReference reference;
  final double? accuracyDegrees;
}

enum OrientationNorthReference { magnetic, trueNorth, unknown }
