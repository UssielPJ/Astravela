import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:astravela/features/astronomy/data/meeus_astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/geocentric_ephemeris.dart';
import 'package:astravela/features/events/domain/planetary_event_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('great-circle separation handles wrap, coincidence and poles', () {
    expect(
      PlanetaryEventSearch.separation(_eq(359, 0), _eq(1, 0)),
      closeTo(2, 1e-10),
    );
    expect(
      PlanetaryEventSearch.separation(_eq(24, 90), _eq(256, 90)),
      closeTo(0, 1e-10),
    );
    expect(
      PlanetaryEventSearch.separation(_eq(1, 0), _eq(181, 0)),
      closeTo(180, 1e-10),
    );
  });

  test('longitude crossing is distinct from minimum angular separation', () {
    final solver = PlanetaryEventSearch(_SyntheticEphemeris());
    final results = <PlanetaryPhenomenon, PlanetaryEventInstant>{};
    for (final kind in [
      PlanetaryPhenomenon.longitudeConjunction,
      PlanetaryPhenomenon.closestApproach,
    ]) {
      results[kind] = solver
          .search(
            kind: kind,
            first: SolarSystemBody.venus,
            second: SolarSystemBody.jupiter,
            startUtc: DateTime.utc(2025, 1, 2),
            endUtc: DateTime.utc(2025, 1, 4),
          )
          .single;
    }
    expect(
      results[PlanetaryPhenomenon.longitudeConjunction]!.atUtc,
      DateTime.utc(2025, 1, 3),
    );
    expect(
      results[PlanetaryPhenomenon.closestApproach]!.atUtc
          .difference(results[PlanetaryPhenomenon.longitudeConjunction]!.atUtc)
          .inHours
          .abs(),
      greaterThan(6),
    );
  });

  test('branch cut does not produce a false conjunction', () {
    final events = PlanetaryEventSearch(_SyntheticEphemeris(offset: 180))
        .search(
          kind: PlanetaryPhenomenon.longitudeConjunction,
          first: SolarSystemBody.venus,
          second: SolarSystemBody.jupiter,
          startUtc: DateTime.utc(2025, 1, 2),
          endUtc: DateTime.utc(2025, 1, 4),
        );
    expect(events, isEmpty);
  });

  test('identity, pair order and half-open query bounds are deterministic', () {
    final solver = PlanetaryEventSearch(_SyntheticEphemeris());
    List<PlanetaryEventInstant> find(
      DateTime start,
      DateTime end,
      bool reverse,
    ) => solver.search(
      kind: PlanetaryPhenomenon.longitudeConjunction,
      first: reverse ? SolarSystemBody.jupiter : SolarSystemBody.venus,
      second: reverse ? SolarSystemBody.venus : SolarSystemBody.jupiter,
      startUtc: start,
      endUtc: end,
    );
    final a = find(
      DateTime.utc(2025, 1, 2),
      DateTime.utc(2025, 1, 4),
      false,
    ).single;
    final b = find(
      DateTime.utc(2025, 1, 3),
      DateTime.utc(2025, 1, 5),
      true,
    ).single;
    expect(a.id, b.id);
    expect(a.atUtc, b.atUtc);
    expect(
      find(DateTime.utc(2025, 1, 2), DateTime.utc(2025, 1, 3), false),
      isEmpty,
    );
  });

  test(
    'refuses invalid windows, unsupported pairs and non-geocentric input',
    () {
      final solver = PlanetaryEventSearch(_SyntheticEphemeris());
      expect(
        () => solver.search(
          kind: PlanetaryPhenomenon.longitudeConjunction,
          first: SolarSystemBody.venus,
          second: SolarSystemBody.jupiter,
          startUtc: DateTime.utc(2025),
          endUtc: DateTime.utc(2027),
        ),
        throwsArgumentError,
      );
      expect(
        () => solver.search(
          kind: PlanetaryPhenomenon.greatestElongation,
          first: SolarSystemBody.sun,
          second: SolarSystemBody.mars,
          startUtc: DateTime.utc(2025),
          endUtc: DateTime.utc(2025, 2),
        ),
        throwsArgumentError,
      );
      expect(
        () =>
            PlanetaryEventSearch(_SyntheticEphemeris(topocentric: true)).search(
              kind: PlanetaryPhenomenon.longitudeConjunction,
              first: SolarSystemBody.venus,
              second: SolarSystemBody.jupiter,
              startUtc: DateTime.utc(2025),
              endUtc: DateTime.utc(2025, 2),
            ),
        throwsStateError,
      );
    },
  );

  test('planetary candidates meet predeclared independent Horizons gates', () {
    final fixture = jsonDecode(
      File('test/fixtures/phase11_horizons.json').readAsStringSync(),
    ) as Map;
    final engine = MeeusAstronomyEngine();
    final solver = PlanetaryEventSearch(engine);
    for (final item in fixture['cases'] as List) {
      final tables = item['tables'] as Map;
      final bodies = tables.keys
          .cast<String>()
          .map(SolarSystemBody.values.byName)
          .toList();
      final aRows = tables[bodies[0].name]['rows'] as List;
      final bRows = tables[bodies[1].name]['rows'] as List;
      expect(aRows.length, bRows.length);
      // Check positions independently as well as timing, at both endpoints
      // and the middle of every frozen series. Gates fixed in living plan.
      for (final index in [0, aRows.length ~/ 2, aRows.length - 1]) {
        for (var bodyIndex = 0; bodyIndex < 2; bodyIndex++) {
          final row = (bodyIndex == 0 ? aRows : bRows)[index] as List;
          final direction = engine.geocentricDirection(
            bodies[bodyIndex],
            DateTime.parse(row[0] as String),
          );
          expect(direction.equatorial.isTopocentric, isFalse);
          expect(
            PlanetaryEventSearch.separation(
              direction.equatorial,
              _eq((row[1] as num).toDouble(), (row[2] as num).toDouble()),
            ),
            lessThanOrEqualTo(0.12),
          );
          expect(
            PlanetaryEventSearch.signedAngle(
              direction.eclipticLongitudeDegrees - (row[3] as num),
            ).abs(),
            lessThanOrEqualTo(0.12),
          );
        }
      }
      for (final name in item['kinds'] as List) {
        final kind = PlanetaryPhenomenon.values.byName(name as String);
        final event = solver
            .search(
              kind: kind,
              first: bodies[0],
              second: bodies[1],
              startUtc: DateTime.parse('${item['start']}T00:00:00Z'),
              endUtc: DateTime.parse('${item['end']}T00:00:00Z'),
            )
            .single;
        final reference = _independentReference(kind, aRows, bRows);
        final error =
            event.atUtc.difference(reference.$1).inMilliseconds.abs() / 60000;
        final limit =
            kind == PlanetaryPhenomenon.closestApproach ||
                kind == PlanetaryPhenomenon.greatestElongation
            ? 60
            : 30;
        expect(
          error,
          lessThanOrEqualTo(limit),
          reason: '${item['id']} $name timing',
        );
        expect(
          (event.separationDegrees - reference.$2).abs(),
          lessThanOrEqualTo(0.12),
          reason: '${item['id']} $name separation',
        );
        // ignore: avoid_print
        print(
          '${item['id']} $name: ${event.atUtc.toIso8601String()}, '
          'timing error ${error.toStringAsFixed(3)} min, separation ${event.separationDegrees.toStringAsFixed(5)} deg',
        );
      }
    }
  });
}

EquatorialCoordinates _eq(double ra, double dec) => EquatorialCoordinates(
  rightAscensionDegrees: ra,
  declinationDegrees: dec,
  frame: 'fixture',
  epoch: 'date',
  isTopocentric: false,
);

class _SyntheticEphemeris implements GeocentricEphemeris {
  _SyntheticEphemeris({this.offset = 0, this.topocentric = false});
  final double offset;
  final bool topocentric;
  @override
  String get engineVersion => 'synthetic-test-only';
  @override
  GeocentricDirection geocentricDirection(
    SolarSystemBody body,
    DateTime atUtc,
  ) {
    final day =
        atUtc.difference(DateTime.utc(2025, 1, 3)).inMilliseconds /
        Duration.millisecondsPerDay;
    final moving = body == SolarSystemBody.jupiter;
    final ra = moving ? (day + offset) % 360 : 0.0;
    final dec = moving ? day + 1 : 0.0;
    return GeocentricDirection(
      equatorial: EquatorialCoordinates(
        rightAscensionDegrees: ra,
        declinationDegrees: dec,
        frame: 'synthetic',
        epoch: 'date',
        isTopocentric: topocentric,
      ),
      eclipticLongitudeDegrees: ra,
      eclipticLatitudeDegrees: dec,
    );
  }
}

// Independent reference: do not call production search/refinement. Linear
// interpolation of Horizons longitude zero; nearest 10-minute sample for
// extrema (<=5-minute sampling quantization, counted inside the frozen gate).
(DateTime, double) _independentReference(
  PlanetaryPhenomenon kind,
  List a,
  List b,
) {
  double wrap(double v) =>
      math.atan2(math.sin(v * math.pi / 180), math.cos(v * math.pi / 180)) *
      180 /
      math.pi;
  double angle(int index) {
    final ra = ((a[index][1] as num) - (b[index][1] as num)) * math.pi / 180;
    final da = (a[index][2] as num) * math.pi / 180;
    final db = (b[index][2] as num) * math.pi / 180;
    return math.acos(
          (math.sin(da) * math.sin(db) +
                  math.cos(da) * math.cos(db) * math.cos(ra))
              .clamp(-1.0, 1.0),
        ) *
        180 /
        math.pi;
  }

  final extrema =
      kind == PlanetaryPhenomenon.closestApproach ||
      kind == PlanetaryPhenomenon.greatestElongation;
  if (extrema) {
    var best = 0;
    for (var i = 1; i < a.length; i++) {
      if (kind == PlanetaryPhenomenon.closestApproach
          ? angle(i) < angle(best)
          : angle(i) > angle(best)) {
        best = i;
      }
    }
    expect(
      best,
      inInclusiveRange(1, a.length - 2),
      reason: 'Reference must bracket extremum',
    );
    return (DateTime.parse(a[best][0] as String), angle(best));
  }
  final offset = kind == PlanetaryPhenomenon.longitudeOpposition ? 180 : 0;
  double value(int i) =>
      wrap((b[i][3] as num).toDouble() - (a[i][3] as num).toDouble() - offset);
  for (var i = 1; i < a.length; i++) {
    final left = value(i - 1);
    final right = value(i);
    if (left * right <= 0 && (right - left).abs() < 180) {
      final fraction = -left / (right - left);
      final start = DateTime.parse(a[i - 1][0] as String);
      final end = DateTime.parse(a[i][0] as String);
      return (
        start.add(
          Duration(
            milliseconds: (end.difference(start).inMilliseconds * fraction)
                .round(),
          ),
        ),
        angle(i - 1) + fraction * (angle(i) - angle(i - 1)),
      );
    }
  }
  throw StateError(
    'Independent reference does not bracket the requested event',
  );
}
