import 'dart:convert';

import 'package:astravela/core/network/resilient_http_client.dart';
import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/core/time/local_time_service.dart';
import 'package:astravela/features/location/data/location_repository.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('selected manual locality is stored and restored', () async {
    final store = MemoryKeyValueStore();
    final repository = OpenMeteoLocationRepository(
      store,
      ResilientHttpClient(MockClient((_) async => http.Response('{}', 200))),
    );
    const location = ObserverLocation(
      id: 'open-meteo-1',
      label: 'Monterrey, Nuevo León, México',
      latitudeDegrees: 25.68,
      longitudeDegrees: -100.31,
      elevationMeters: 540,
      ianaTimeZone: 'America/Monterrey',
      countryCode: 'MX',
    );

    expect(await repository.currentLocation(), isNull);
    await repository.select(location);
    final restored = await repository.currentLocation();
    expect(restored?.id, location.id);
    expect(restored?.ianaTimeZone, location.ianaTimeZone);
    expect(restored?.elevationMeters, 540);
  });

  test(
    'Open-Meteo geocoding response keeps IANA timezone and elevation',
    () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'geocoding-api.open-meteo.com');
        expect(request.url.queryParameters['language'], 'es');
        return http.Response(
          jsonEncode({
            'results': [
              {
                'id': 3995465,
                'name': 'Monterrey',
                'latitude': 25.67507,
                'longitude': -100.31847,
                'elevation': 543.0,
                'timezone': 'America/Monterrey',
                'country_code': 'MX',
                'country': 'México',
                'admin1': 'Nuevo León',
              },
            ],
          }),
          200,
        );
      });
      final repository = OpenMeteoLocationRepository(
        MemoryKeyValueStore(),
        ResilientHttpClient(client),
      );

      final results = await repository.search('Monterrey');
      expect(results, hasLength(1));
      expect(results.single.label, 'Monterrey, Nuevo León, México');
      expect(results.single.ianaTimeZone, 'America/Monterrey');
      expect(results.single.elevationMeters, 543);
    },
  );

  test('IANA conversion crosses local midnight without changing UTC', () {
    final service = LocalTimeService();
    final utc = DateTime.utc(2026, 1, 1, 2, 30);
    final mexico = service.atLocation(utc, 'America/Monterrey');
    expect(mexico.year, 2025);
    expect(mexico.month, 12);
    expect(mexico.day, 31);
    expect(mexico.hour, 20);
    expect(utc, DateTime.utc(2026, 1, 1, 2, 30));
  });

  test('IANA conversion honors a daylight-saving clock jump', () {
    final service = LocalTimeService();
    final before = service.atLocation(
      DateTime.utc(2026, 3, 8, 6, 30),
      'America/New_York',
    );
    final after = service.atLocation(
      DateTime.utc(2026, 3, 8, 7, 30),
      'America/New_York',
    );
    expect((before.hour, before.minute), (1, 30));
    expect((after.hour, after.minute), (3, 30));
  });
}
