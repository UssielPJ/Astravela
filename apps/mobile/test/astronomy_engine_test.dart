import 'package:astravela/features/astronomy/data/meeus_astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/astronomy_engine.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const observer = ObserverLocation(
    id: 'horizons-montemorelos-fixture',
    label: 'Montemorelos reference site',
    latitudeDegrees: 25.1892,
    longitudeDegrees: -99.8281,
    elevationMeters: 430,
    ianaTimeZone: 'America/Monterrey',
  );
  final atUtc = DateTime.utc(2025, 1, 15, 6);
  final engine = MeeusAstronomyEngine();

  // Frozen from JPL Horizons API v1.3, DE441, 2026-12-23 retrieval.
  // CENTER=coord@399, SITE_COORD=-99.8281,25.1892,0.43,
  // APPARENT=AIRLESS, QUANTITIES=2,4, ANG_FORMAT=DEG.
  final fixtures =
      <SolarSystemBody, ({double ra, double dec, double az, double el})>{
        SolarSystemBody.sun: (
          ra: 297.293635472,
          dec: -21.070150162,
          az: 287.721627819,
          el: -78.075485375,
        ),
        SolarSystemBody.moon: (
          ra: 135.465285268,
          dec: 20.850085651,
          az: 92.565850562,
          el: 61.794397611,
        ),
        SolarSystemBody.jupiter: (
          ra: 70.541398084,
          dec: 21.676161036,
          az: 270.932299023,
          el: 58.167452379,
        ),
      };

  for (final entry in fixtures.entries) {
    test(
      '${entry.key.name} proof of concept stays near Horizons fixture',
      () async {
        final result = await engine.position(
          body: entry.key,
          atUtc: atUtc,
          observer: observer,
        );
        expect(
          _angularDifference(
            result.equatorial.rightAscensionDegrees,
            entry.value.ra,
          ),
          lessThan(0.35),
        );
        expect(
          (result.equatorial.declinationDegrees - entry.value.dec).abs(),
          lessThan(0.35),
        );
        expect(
          _angularDifference(
            result.horizontal.azimuthDegreesTrueNorth,
            entry.value.az,
          ),
          lessThan(0.35),
        );
        expect(
          (result.horizontal.elevationDegrees - entry.value.el).abs(),
          lessThan(0.35),
        );
      },
    );
  }
}

double _angularDifference(double a, double b) {
  final raw = (a - b).abs() % 360;
  return raw > 180 ? 360 - raw : raw;
}
