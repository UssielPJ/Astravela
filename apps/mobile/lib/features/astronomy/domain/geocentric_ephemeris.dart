import 'astronomy_engine.dart';

/// Apparent, airless, Earth-centred direction. No terrestrial observer or
/// topocentric parallax is involved. Angles are degrees, epoch is date.
class GeocentricDirection {
  const GeocentricDirection({
    required this.equatorial,
    required this.eclipticLongitudeDegrees,
    required this.eclipticLatitudeDegrees,
  });

  final EquatorialCoordinates equatorial;
  final double eclipticLongitudeDegrees;
  final double eclipticLatitudeDegrees;
}

/// Synchronous numerical boundary intended for bounded background batches.
abstract interface class GeocentricEphemeris {
  String get engineVersion;
  GeocentricDirection geocentricDirection(SolarSystemBody body, DateTime atUtc);
}
