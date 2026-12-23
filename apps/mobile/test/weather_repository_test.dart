import 'dart:convert';

import 'package:astravela/core/domain/data_provenance.dart';
import 'package:astravela/core/network/resilient_http_client.dart';
import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:astravela/features/weather/data/open_meteo_weather_client.dart';
import 'package:astravela/features/weather/data/weather_repository.dart';
import 'package:astravela/features/weather/domain/weather_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const location = ObserverLocation(
    id: 'test-location',
    label: 'Localidad de prueba',
    latitudeDegrees: 25.18,
    longitudeDegrees: -99.82,
    elevationMeters: 430,
    ianaTimeZone: 'America/Monterrey',
  );
  final retrievedAt = DateTime.utc(2026, 12, 23, 12);

  test('typed client interprets every requested weather variable', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['timeformat'], 'unixtime');
      expect(request.url.queryParameters['forecast_hours'], '48');
      return http.Response(jsonEncode(_providerPayload), 200);
    });
    final source = OpenMeteoWeatherClient(
      ResilientHttpClient(client),
      now: () => retrievedAt,
    );

    final forecast = await source.fetch(location);
    final hour = forecast.hours.single;
    expect(
      hour.atUtc,
      DateTime.fromMillisecondsSinceEpoch(1808568000000, isUtc: true),
    );
    expect(hour.temperatureCelsius, 14.2);
    expect(hour.relativeHumidityPercent, 78);
    expect(hour.cloudCoverPercent, 21);
    expect(hour.cloudCoverLowPercent, 10);
    expect(hour.cloudCoverMidPercent, 7);
    expect(hour.cloudCoverHighPercent, 4);
    expect(hour.windSpeedKph, 9.6);
    expect(hour.windDirectionDegrees, 142);
    expect(hour.precipitationMillimeters, 0.2);
    expect(hour.visibilityMeters, 18400);
    expect(hour.dewPointCelsius, 10.3);
    expect(forecast.provenance.kind, DataKind.forecast);
  });

  test('mismatched provider arrays are rejected', () async {
    final invalid = Map<String, Object?>.from(_providerPayload);
    final hourly = Map<String, Object?>.from(
      invalid['hourly']! as Map<String, Object?>,
    );
    hourly['cloud_cover'] = <Object?>[];
    invalid['hourly'] = hourly;
    final source = OpenMeteoWeatherClient(
      ResilientHttpClient(
        MockClient((_) async => http.Response(jsonEncode(invalid), 200)),
      ),
      now: () => retrievedAt,
    );
    expect(() => source.fetch(location), throwsFormatException);
  });

  test('fresh cache prevents duplicate requests', () async {
    final store = MemoryKeyValueStore();
    final remote = _FakeWeatherSource(_forecast(retrievedAt));
    final repository = CachedWeatherRepository(
      remote,
      store,
      now: () => retrievedAt,
    );

    final first = await repository.load(location);
    final second = await repository.load(location);
    expect(first.freshness, WeatherFreshness.live);
    expect(second.freshness, WeatherFreshness.cached);
    expect(remote.calls, 1);
  });

  test('stale cache is recovered when refresh fails offline', () async {
    final store = MemoryKeyValueStore();
    final initialRemote = _FakeWeatherSource(_forecast(retrievedAt));
    final initial = CachedWeatherRepository(
      initialRemote,
      store,
      now: () => retrievedAt,
    );
    await initial.load(location);
    final offlineRemote = _FakeWeatherSource(null);
    final offline = CachedWeatherRepository(
      offlineRemote,
      store,
      now: () => retrievedAt.add(const Duration(hours: 2)),
    );

    final recovered = await offline.load(location);
    expect(recovered.freshness, WeatherFreshness.stale);
    expect(recovered.refreshError, contains('sin red'));
    expect(recovered.forecast.hours, isNotEmpty);
  });

  test('network failure without cache remains an explicit error', () async {
    final repository = CachedWeatherRepository(
      _FakeWeatherSource(null),
      MemoryKeyValueStore(),
      now: () => retrievedAt,
    );
    expect(() => repository.load(location), throwsA(isA<NetworkException>()));
  });
}

const _providerPayload = <String, Object?>{
  'hourly': <String, Object?>{
    'time': <Object?>[1808568000],
    'temperature_2m': <Object?>[14.2],
    'relative_humidity_2m': <Object?>[78],
    'cloud_cover': <Object?>[21],
    'cloud_cover_low': <Object?>[10],
    'cloud_cover_mid': <Object?>[7],
    'cloud_cover_high': <Object?>[4],
    'wind_speed_10m': <Object?>[9.6],
    'wind_direction_10m': <Object?>[142],
    'precipitation': <Object?>[0.2],
    'visibility': <Object?>[18400],
    'dew_point_2m': <Object?>[10.3],
  },
};

WeatherForecast _forecast(DateTime retrievedAt) => WeatherForecast(
  locationId: 'test-location',
  hours: [
    WeatherHour(
      atUtc: retrievedAt,
      temperatureCelsius: 14,
      relativeHumidityPercent: 70,
      cloudCoverPercent: 20,
      cloudCoverLowPercent: 10,
      cloudCoverMidPercent: 5,
      cloudCoverHighPercent: 5,
      windSpeedKph: 8,
      windDirectionDegrees: 90,
      precipitationMillimeters: 0,
      visibilityMeters: 20000,
      dewPointCelsius: 8,
    ),
  ],
  provenance: DataProvenance(
    sourceName: 'Open-Meteo',
    sourceUrl: Uri.parse('https://open-meteo.com/'),
    retrievedAt: retrievedAt,
    validUntil: retrievedAt.add(const Duration(minutes: 90)),
    kind: DataKind.forecast,
    quality: DataQuality.estimated,
  ),
);

class _FakeWeatherSource implements WeatherDataSource {
  _FakeWeatherSource(this.response);

  final WeatherForecast? response;
  int calls = 0;

  @override
  Future<WeatherForecast> fetch(ObserverLocation location) async {
    calls += 1;
    final value = response;
    if (value == null) throw const NetworkException('sin red');
    return value;
  }
}
