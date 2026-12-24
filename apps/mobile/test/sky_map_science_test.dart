import 'dart:io';
import 'dart:math' as math;

import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:astravela/features/sky_map/domain/sky_projection.dart';
import 'package:astravela/features/sky_map/domain/star_catalog.dart';
import 'package:astravela/features/sky_map/domain/stellar_position_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generated BSC5P subset has 518 unique validated bright stars', () {
    final catalog = StarCatalog.decode(
      File('assets/catalogs/bright_stars_v1.json').readAsStringSync(),
    );
    expect(catalog.entries, hasLength(518));
    expect(catalog.entries.map((star) => star.id).toSet(), hasLength(518));
    expect(catalog.entries.every((star) => star.visualMagnitude <= 4), isTrue);
    expect(catalog.search('Sirius').single.hrNumber, 2491);
    expect(catalog.search('HR 7001').single.commonName, 'Vega');
    expect(
      catalog.entries.where((star) => star.commonName != null).length,
      243,
    );
  });

  test('proper motion and precession reproduce Meeus Theta Persei example', () {
    const raJ2000 = 41.0499416667;
    const decJ2000 = 49.2284666667;
    final pmRaCoordinateArcsec = 0.03425 * 15;
    final star = StarCatalogEntry(
      id: 'fixture',
      hrNumber: 0,
      rightAscensionDegreesJ2000: raJ2000,
      declinationDegreesJ2000: decJ2000,
      epochJulianYear: 2000,
      visualMagnitude: 0,
      properMotionRaCosDecArcsecPerYear:
          pmRaCoordinateArcsec * math.cos(decJ2000 * math.pi / 180),
      properMotionDecArcsecPerYear: -0.0895,
      source: 'Meeus Astronomical Algorithms, example 21.a',
    );
    const observer = ObserverLocation(
      id: 'greenwich',
      label: 'Greenwich',
      latitudeDegrees: 51.4779,
      longitudeDegrees: 0,
      ianaTimeZone: 'Etc/UTC',
    );
    final result = const StellarPositionEngine().position(
      star: star,
      atUtc: DateTime.utc(2028, 11, 13, 4, 33, 36),
      observer: observer,
    );
    expect(
      result.meanCoordinatesOfDate.rightAscensionDegrees,
      closeTo(41.5472125, 0.001),
    );
    expect(
      result.meanCoordinatesOfDate.declinationDegrees,
      closeTo(49.3484833, 0.001),
    );
    expect(result.meanCoordinatesOfDate.frame, contains('not apparent'));
  });

  test('perspective projection round-trips across azimuth zero', () {
    const projection = PerspectiveSkyProjection();
    const camera = SkyCamera(
      azimuthDegrees: 359,
      elevationDegrees: 25,
      fieldOfViewDegrees: 70,
    );
    const input = SkyDirection(azimuthDegrees: 1, elevationDegrees: 26);
    final screen = projection.project(
      direction: input,
      camera: camera,
      aspectRatio: 9 / 16,
    );
    expect(screen, isNotNull);
    final output = projection.unproject(
      point: screen!,
      camera: camera,
      aspectRatio: 9 / 16,
    );
    expect(
      _circularDifference(output.azimuthDegrees, input.azimuthDegrees),
      lessThan(1e-9),
    );
    expect(output.elevationDegrees, closeTo(input.elevationDegrees, 1e-9));
  });

  test('projection remains finite near zenith and respects culling', () {
    const projection = PerspectiveSkyProjection();
    const camera = SkyCamera(
      azimuthDegrees: 180,
      elevationDegrees: 89,
      fieldOfViewDegrees: 50,
    );
    final point = projection.project(
      direction: const SkyDirection(
        azimuthDegrees: 182,
        elevationDegrees: 89.5,
      ),
      camera: camera,
      aspectRatio: 1,
    );
    expect(point, isNotNull);
    expect(point!.xNormalized.isFinite && point.yNormalized.isFinite, isTrue);
    expect(
      projection.project(
        direction: const SkyDirection(azimuthDegrees: 0, elevationDegrees: -89),
        camera: camera,
        aspectRatio: 1,
      ),
      isNull,
    );
  });
}

double _circularDifference(double first, double second) {
  final raw = (first - second).abs() % 360;
  return raw > 180 ? 360 - raw : raw;
}
