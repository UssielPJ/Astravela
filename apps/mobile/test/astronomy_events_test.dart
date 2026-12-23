import 'package:astravela/features/astronomy/data/meeus_astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/astronomy_engine.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = MeeusAstronomyEngine();

  test('lunar illumination matches frozen Horizons references', () async {
    const fixtures = <String, double>{
      '2025-01-15T06:00:00Z': 0.9816357,
      '2025-03-20T12:00:00Z': 0.6967987,
      '2025-06-21T06:00:00Z': 0.2296438,
      '2025-09-22T22:00:00Z': 0.0108663,
      '2025-12-21T12:00:00Z': 0.0212526,
    };
    for (final fixture in fixtures.entries) {
      final actual = await engine.lunarIllumination(
        DateTime.parse(fixture.key),
      );
      // Meeus geocentric illumination is accepted within 0.8 percentage
      // points of the Horizons topocentric disk fraction.
      expect(actual.fraction, closeTo(fixture.value, 0.008));
      expect(actual.phaseCycleDegrees, inInclusiveRange(0, 360));
      expect(actual.phaseAngleDegrees, inInclusiveRange(0, 180));
    }
  });

  test(
    'solar events retain missing polar events instead of midnight',
    () async {
      final polarNight = await engine.twilight(
        localDate: DateTime(2025, 12, 21),
        observer: _tromso,
      );
      expect(polarNight.sunriseState, HorizonEventState.alwaysBelow);
      expect(polarNight.sunriseUtc, isNull);
      expect(polarNight.sunsetUtc, isNull);
      expect(polarNight.solarTransitUtc, isNotNull);
      expect(polarNight.civilState, HorizonEventState.normal);

      final midnightSun = await engine.twilight(
        localDate: DateTime(2025, 6, 21),
        observer: _tromso,
      );
      expect(midnightSun.sunriseState, HorizonEventState.alwaysAbove);
      expect(midnightSun.astronomicalState, HorizonEventState.alwaysAbove);
      expect(midnightSun.astronomicalDarkness, isEmpty);
    },
  );

  test(
    'twilight returns ordered events and darkness across midnight',
    () async {
      final result = await engine.twilight(
        localDate: DateTime(2025, 1, 15),
        observer: _mexico,
      );
      expect(result.sunriseState, HorizonEventState.normal);
      expect(result.astronomicalDawnUtc, isNotNull);
      expect(result.sunriseUtc!.isAfter(result.astronomicalDawnUtc!), isTrue);
      expect(result.sunsetUtc!.isBefore(result.astronomicalDuskUtc!), isTrue);
      expect(result.astronomicalDarkness, hasLength(2));
      expect(
        result.astronomicalDarkness.first.startUtc,
        result.localDayStartUtc,
      );
      expect(result.astronomicalDarkness.last.endUtc, result.localDayEndUtc);
      _expectNear(result.sunriseUtc!, '2025-01-15T13:26:27Z');
      _expectNear(result.sunsetUtc!, '2025-01-16T00:11:30Z');
      _expectNear(result.astronomicalDawnUtc!, '2025-01-15T12:06:08Z');
      _expectNear(result.astronomicalDuskUtc!, '2025-01-16T01:31:48Z');
      _expectNear(result.solarTransitUtc!, '2025-01-15T18:49:00Z');
      expect(result.maximumSolarElevationDegrees, closeTo(43.83916137, 0.02));
    },
  );

  test('lunar rise, set and transit match frozen Horizons crossings', () async {
    final result = await engine.riseSet(
      body: SolarSystemBody.moon,
      localDate: DateTime(2025, 1, 15),
      observer: _mexico,
    );
    _expectNear(result.riseUtc!, '2025-01-16T02:10:55Z');
    _expectNear(result.setUtc!, '2025-01-15T14:49:59Z');
    _expectNear(result.transitUtc!, '2025-01-15T08:03:00Z');
    expect(result.maximumElevationDegrees, closeTo(85.313664713, 0.03));
  });

  test('local civil-day bounds honor a 23-hour DST transition', () async {
    final result = await engine.twilight(
      localDate: DateTime(2025, 3, 9),
      observer: _newYork,
    );
    expect(result.localDayDuration, const Duration(hours: 23));
  });

  test(
    'all nine bodies provide a transit and explicit horizon state',
    () async {
      for (final body in SolarSystemBody.values) {
        final event = await engine.riseSet(
          body: body,
          localDate: DateTime(2025, 1, 15),
          observer: _mexico,
        );
        expect(event.transitUtc, isNotNull, reason: body.name);
        expect(event.maximumElevationDegrees, isNotNull, reason: body.name);
        if (event.state != HorizonEventState.normal) {
          expect(event.riseUtc, isNull, reason: body.name);
          expect(event.setUtc, isNull, reason: body.name);
        }
      }
    },
  );
}

void _expectNear(DateTime actual, String expectedIso) {
  expect(
    actual.difference(DateTime.parse(expectedIso)).inSeconds.abs(),
    lessThan(90),
  );
}

const _mexico = ObserverLocation(
  id: 'mexico',
  label: 'Montemorelos',
  latitudeDegrees: 25.1892,
  longitudeDegrees: -99.8281,
  elevationMeters: 430,
  ianaTimeZone: 'America/Monterrey',
);

const _tromso = ObserverLocation(
  id: 'tromso',
  label: 'Tromsø',
  latitudeDegrees: 69.6492,
  longitudeDegrees: 18.9553,
  elevationMeters: 10,
  ianaTimeZone: 'Europe/Oslo',
);

const _newYork = ObserverLocation(
  id: 'new-york',
  label: 'New York',
  latitudeDegrees: 40.7128,
  longitudeDegrees: -74.006,
  elevationMeters: 10,
  ianaTimeZone: 'America/New_York',
);
