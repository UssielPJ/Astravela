import 'package:astravela/features/astronomy/data/meeus_astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/astronomy_engine.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = MeeusAstronomyEngine();

  test(
    'Sydney solstice solar and lunar events match frozen USNO v4.0.1',
    () async {
      final twilight = await engine.twilight(
        localDate: DateTime(2025, 6, 21),
        observer: _sydney,
      );
      _expectNear(twilight.sunriseUtc!, DateTime.utc(2025, 6, 20, 21), 3);
      _expectNear(
        twilight.solarTransitUtc!,
        DateTime.utc(2025, 6, 21, 1, 57),
        3,
      );
      _expectNear(twilight.sunsetUtc!, DateTime.utc(2025, 6, 21, 6, 54), 3);

      final moon = await engine.riseSet(
        body: SolarSystemBody.moon,
        localDate: DateTime(2025, 6, 21),
        observer: _sydney,
      );
      _expectNear(moon.riseUtc!, DateTime.utc(2025, 6, 20, 15, 57), 6);
      _expectNear(moon.transitUtc!, DateTime.utc(2025, 6, 20, 21, 35), 6);
      _expectNear(moon.setUtc!, DateTime.utc(2025, 6, 21, 3, 6), 6);
    },
  );

  test('Quito equinox events preserve local-day UTC date crossings', () async {
    final twilight = await engine.twilight(
      localDate: DateTime(2025, 3, 20),
      observer: _quito,
    );
    _expectNear(twilight.sunriseUtc!, DateTime.utc(2025, 3, 20, 11, 18), 3);
    _expectNear(
      twilight.solarTransitUtc!,
      DateTime.utc(2025, 3, 20, 17, 21),
      3,
    );
    _expectNear(twilight.sunsetUtc!, DateTime.utc(2025, 3, 20, 23, 24), 3);

    final moon = await engine.riseSet(
      body: SolarSystemBody.moon,
      localDate: DateTime(2025, 3, 20),
      observer: _quito,
    );
    _expectNear(moon.transitUtc!, DateTime.utc(2025, 3, 20, 9, 37), 6);
    _expectNear(moon.setUtc!, DateTime.utc(2025, 3, 20, 15, 49), 6);
    _expectNear(moon.riseUtc!, DateTime.utc(2025, 3, 21, 4, 15), 6);
    expect(moon.riseUtc!.day, 21);
  });

  test(
    'Tromso polar absence is distinct from a fabricated midnight event',
    () async {
      final twilight = await engine.twilight(
        localDate: DateTime(2025, 12, 21),
        observer: _tromso,
      );
      expect(twilight.sunriseState, HorizonEventState.alwaysBelow);
      expect(twilight.sunriseUtc, isNull);
      expect(twilight.sunsetUtc, isNull);
      expect(twilight.civilDawnUtc, isNotNull);
      expect(twilight.civilDuskUtc, isNotNull);
    },
  );
}

void _expectNear(DateTime actual, DateTime expected, int minutes) {
  expect(
    actual.difference(expected).abs(),
    lessThanOrEqualTo(Duration(minutes: minutes)),
  );
}

const _sydney = ObserverLocation(
  id: 'sydney-usno',
  label: 'Sydney',
  latitudeDegrees: -33.8688,
  longitudeDegrees: 151.2093,
  elevationMeters: 0,
  ianaTimeZone: 'Australia/Sydney',
);

const _quito = ObserverLocation(
  id: 'quito-usno',
  label: 'Quito',
  latitudeDegrees: -0.1807,
  longitudeDegrees: -78.4678,
  elevationMeters: 0,
  ianaTimeZone: 'America/Guayaquil',
);

const _tromso = ObserverLocation(
  id: 'tromso-usno',
  label: 'Tromsø',
  latitudeDegrees: 69.6492,
  longitudeDegrees: 18.9553,
  elevationMeters: 0,
  ianaTimeZone: 'Europe/Oslo',
);
