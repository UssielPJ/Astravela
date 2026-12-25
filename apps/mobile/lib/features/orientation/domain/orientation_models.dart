import 'dart:math' as math;

enum OrientationNorthReference { magnetic, trueNorth, unknown }

enum OrientationQuality {
  available,
  limited,
  magneticInterference,
  noNorth,
  insufficientSensors,
  stale,
  unavailable,
}

class OrientationCapabilities {
  const OrientationCapabilities({
    required this.rotationVector,
    required this.geomagneticRotationVector,
    required this.gyroscope,
    required this.accelerometer,
    required this.magnetometer,
    required this.gravity,
  });

  final bool rotationVector;
  final bool geomagneticRotationVector;
  final bool gyroscope;
  final bool accelerometer;
  final bool magnetometer;
  final bool gravity;

  bool get hasAbsoluteOrientation =>
      rotationVector || geomagneticRotationVector;
}

class RawOrientationReading {
  const RawOrientationReading({
    required this.east,
    required this.magneticNorth,
    required this.up,
    required this.timestampUtc,
    required this.sensorAccuracy,
    required this.source,
    this.screenUpEast,
    this.screenUpMagneticNorth,
    this.screenUpWorldUp,
  });

  final double east;
  final double magneticNorth;
  final double up;
  final DateTime timestampUtc;
  final int sensorAccuracy;
  final String source;
  final double? screenUpEast;
  final double? screenUpMagneticNorth;
  final double? screenUpWorldUp;
}

class PhysicalOrientation {
  const PhysicalOrientation({
    required this.azimuthDegrees,
    required this.elevationDegrees,
    required this.reference,
    required this.quality,
    required this.timestampUtc,
    required this.source,
    this.declinationDegrees,
    this.rollDegrees = 0,
  });

  final double azimuthDegrees;
  final double elevationDegrees;
  final OrientationNorthReference reference;
  final OrientationQuality quality;
  final DateTime timestampUtc;
  final String source;
  final double? declinationDegrees;
  final double rollDegrees;

  Duration ageAt(DateTime now) => now.toUtc().difference(timestampUtc.toUtc());
}

abstract interface class PhysicalOrientationSource {
  Stream<RawOrientationReading> get readings;
  Future<OrientationCapabilities> capabilities();
  Future<double?> declinationDegrees({
    required double latitudeDegrees,
    required double longitudeDegrees,
    required double altitudeMeters,
    required DateTime atUtc,
  });
}

class OrientationMath {
  const OrientationMath._();

  /// Extracts the rear-camera sight line from an Android row-major rotation
  /// matrix. The matrix maps device axes to east/north/up; the camera is -Z.
  /// Screen portrait/landscape rotation does not change this physical axis.
  static (double east, double north, double up) rearSightFromRotationMatrix(
    List<double> matrix,
  ) {
    if (matrix.length != 9) {
      throw ArgumentError.value(matrix.length, 'matrix.length', 'must be 9');
    }
    return (-matrix[2], -matrix[5], -matrix[8]);
  }

  static double normalizeDegrees(double value) {
    final normalized = value % 360;
    return normalized < 0 ? normalized + 360 : normalized;
  }

  static double signedAngularDelta(double from, double to) =>
      ((to - from + 540) % 360) - 180;

  static PhysicalOrientation resolve(
    RawOrientationReading reading, {
    required double? eastPositiveDeclinationDegrees,
    DateTime? now,
  }) {
    final horizontal = math.sqrt(
      reading.east * reading.east +
          reading.magneticNorth * reading.magneticNorth,
    );
    final magneticAzimuth = normalizeDegrees(
      math.atan2(reading.east, reading.magneticNorth) * 180 / math.pi,
    );
    final elevation = math.atan2(reading.up, horizontal) * 180 / math.pi;
    final roll = _rollDegrees(reading);
    final stale =
        (now ?? DateTime.now().toUtc()).difference(reading.timestampUtc).abs() >
        const Duration(seconds: 2);
    final quality = stale
        ? OrientationQuality.stale
        : switch (reading.sensorAccuracy) {
            0 => OrientationQuality.magneticInterference,
            1 => OrientationQuality.limited,
            _ => OrientationQuality.available,
          };
    return PhysicalOrientation(
      azimuthDegrees: normalizeDegrees(
        magneticAzimuth + (eastPositiveDeclinationDegrees ?? 0),
      ),
      elevationDegrees: elevation.clamp(-90, 90),
      reference: eastPositiveDeclinationDegrees == null
          ? OrientationNorthReference.magnetic
          : OrientationNorthReference.trueNorth,
      quality: quality,
      timestampUtc: reading.timestampUtc,
      source: reading.source,
      declinationDegrees: eastPositiveDeclinationDegrees,
      rollDegrees: roll,
    );
  }

  static double angularSeparation({
    required double azimuthA,
    required double elevationA,
    required double azimuthB,
    required double elevationB,
  }) {
    final azA = azimuthA * math.pi / 180;
    final elA = elevationA * math.pi / 180;
    final azB = azimuthB * math.pi / 180;
    final elB = elevationB * math.pi / 180;
    final cosine =
        math.sin(elA) * math.sin(elB) +
        math.cos(elA) * math.cos(elB) * math.cos(azA - azB);
    return math.acos(cosine.clamp(-1, 1)) * 180 / math.pi;
  }

  static RawOrientationReading slerpDirection(
    RawOrientationReading previous,
    RawOrientationReading next,
    double amount,
  ) {
    final a = _normalized(previous.east, previous.magneticNorth, previous.up);
    final b = _normalized(next.east, next.magneticNorth, next.up);
    final dot = (a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3).clamp(-1, 1);
    final t = amount.clamp(0, 1).toDouble();
    late final (double, double, double) result;
    if (dot > .9995) {
      result = _normalized(
        a.$1 + (b.$1 - a.$1) * t,
        a.$2 + (b.$2 - a.$2) * t,
        a.$3 + (b.$3 - a.$3) * t,
      );
    } else {
      final theta = math.acos(dot);
      final denominator = math.sin(theta);
      final wa = math.sin((1 - t) * theta) / denominator;
      final wb = math.sin(t * theta) / denominator;
      result = (
        a.$1 * wa + b.$1 * wb,
        a.$2 * wa + b.$2 * wb,
        a.$3 * wa + b.$3 * wb,
      );
    }
    final screenUp = _slerpOptionalScreen(previous, next, t);
    return RawOrientationReading(
      east: result.$1,
      magneticNorth: result.$2,
      up: result.$3,
      timestampUtc: next.timestampUtc,
      sensorAccuracy: next.sensorAccuracy,
      source: next.source,
      screenUpEast: screenUp?.$1,
      screenUpMagneticNorth: screenUp?.$2,
      screenUpWorldUp: screenUp?.$3,
    );
  }

  static (double, double, double)? _slerpOptionalScreen(
    RawOrientationReading previous,
    RawOrientationReading next,
    double amount,
  ) {
    if (previous.screenUpEast == null ||
        previous.screenUpMagneticNorth == null ||
        previous.screenUpWorldUp == null ||
        next.screenUpEast == null ||
        next.screenUpMagneticNorth == null ||
        next.screenUpWorldUp == null) {
      return next.screenUpEast == null ||
              next.screenUpMagneticNorth == null ||
              next.screenUpWorldUp == null
          ? null
          : _normalized(
              next.screenUpEast!,
              next.screenUpMagneticNorth!,
              next.screenUpWorldUp!,
            );
    }
    final a = RawOrientationReading(
      east: previous.screenUpEast!,
      magneticNorth: previous.screenUpMagneticNorth!,
      up: previous.screenUpWorldUp!,
      timestampUtc: previous.timestampUtc,
      sensorAccuracy: previous.sensorAccuracy,
      source: previous.source,
    );
    final b = RawOrientationReading(
      east: next.screenUpEast!,
      magneticNorth: next.screenUpMagneticNorth!,
      up: next.screenUpWorldUp!,
      timestampUtc: next.timestampUtc,
      sensorAccuracy: next.sensorAccuracy,
      source: next.source,
    );
    final result = slerpDirection(a, b, amount);
    return (result.east, result.magneticNorth, result.up);
  }

  static double _rollDegrees(RawOrientationReading reading) {
    final sx = reading.screenUpEast;
    final sy = reading.screenUpMagneticNorth;
    final sz = reading.screenUpWorldUp;
    if (sx == null || sy == null || sz == null) return 0;
    final sight = _normalized(reading.east, reading.magneticNorth, reading.up);
    var right = _cross(sight, (0, 0, 1));
    if (_length(right) < 1e-8) right = (1, 0, 0);
    right = _normalizeRecord(right);
    final referenceUp = _normalizeRecord(_cross(right, sight));
    final screenUp = _normalized(sx, sy, sz);
    return math.atan2(_dot(screenUp, right), _dot(screenUp, referenceUp)) *
        180 /
        math.pi;
  }

  static double _dot((double, double, double) a, (double, double, double) b) =>
      a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

  static (double, double, double) _cross(
    (double, double, double) a,
    (double, double, double) b,
  ) => (
    a.$2 * b.$3 - a.$3 * b.$2,
    a.$3 * b.$1 - a.$1 * b.$3,
    a.$1 * b.$2 - a.$2 * b.$1,
  );

  static double _length((double, double, double) value) =>
      math.sqrt(_dot(value, value));

  static (double, double, double) _normalizeRecord(
    (double, double, double) value,
  ) => _normalized(value.$1, value.$2, value.$3);

  static (double, double, double) _normalized(double x, double y, double z) {
    final length = math.sqrt(x * x + y * y + z * z);
    if (length < 1e-12) return (0, 1, 0);
    return (x / length, y / length, z / length);
  }
}
