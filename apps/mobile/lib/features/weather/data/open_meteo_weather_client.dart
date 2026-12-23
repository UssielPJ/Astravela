import 'dart:convert';

import '../../../core/domain/data_provenance.dart';
import '../../../core/network/resilient_http_client.dart';
import '../../location/domain/observer_location.dart';
import '../domain/weather_models.dart';

abstract interface class WeatherDataSource {
  Future<WeatherForecast> fetch(ObserverLocation location);
}

class OpenMeteoWeatherClient implements WeatherDataSource {
  OpenMeteoWeatherClient(this._httpClient, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _variables = <String>[
    'temperature_2m',
    'relative_humidity_2m',
    'cloud_cover',
    'cloud_cover_low',
    'cloud_cover_mid',
    'cloud_cover_high',
    'wind_speed_10m',
    'wind_direction_10m',
    'precipitation',
    'visibility',
    'dew_point_2m',
  ];

  final ResilientHttpClient _httpClient;
  final DateTime Function() _now;

  @override
  Future<WeatherForecast> fetch(ObserverLocation location) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': location.latitudeDegrees.toString(),
      'longitude': location.longitudeDegrees.toString(),
      'hourly': _variables.join(','),
      'forecast_hours': '48',
      'timeformat': 'unixtime',
      'timezone': 'GMT',
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
      'precipitation_unit': 'mm',
    });
    final response = await _httpClient.get(uri);
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Respuesta meteorológica inválida.');
    }
    final hourly = decoded['hourly'];
    if (hourly is! Map<String, Object?>) {
      throw const FormatException('Faltan datos horarios.');
    }
    final times = _list(hourly, 'time');
    if (times.isEmpty) {
      throw const FormatException('El pronóstico no contiene horas.');
    }
    final fields = <String, List<Object?>>{
      for (final variable in _variables) variable: _list(hourly, variable),
    };
    if (fields.values.any((values) => values.length != times.length)) {
      throw const FormatException('Las series meteorológicas no coinciden.');
    }
    final hours = <WeatherHour>[];
    for (var index = 0; index < times.length; index++) {
      final unixSeconds = times[index];
      if (unixSeconds is! num) {
        throw const FormatException('Marca temporal meteorológica inválida.');
      }
      double? value(String key) => _numberOrNull(fields[key]![index]);
      hours.add(
        WeatherHour(
          atUtc: DateTime.fromMillisecondsSinceEpoch(
            unixSeconds.toInt() * 1000,
            isUtc: true,
          ),
          temperatureCelsius: value('temperature_2m'),
          relativeHumidityPercent: value('relative_humidity_2m'),
          cloudCoverPercent: value('cloud_cover'),
          cloudCoverLowPercent: value('cloud_cover_low'),
          cloudCoverMidPercent: value('cloud_cover_mid'),
          cloudCoverHighPercent: value('cloud_cover_high'),
          windSpeedKph: value('wind_speed_10m'),
          windDirectionDegrees: value('wind_direction_10m'),
          precipitationMillimeters: value('precipitation'),
          visibilityMeters: value('visibility'),
          dewPointCelsius: value('dew_point_2m'),
        ),
      );
    }
    final retrievedAt = _now().toUtc();
    return WeatherForecast(
      locationId: location.id,
      hours: List.unmodifiable(hours),
      provenance: DataProvenance(
        sourceName: 'Open-Meteo',
        sourceUrl: uri,
        retrievedAt: retrievedAt,
        validUntil: retrievedAt.add(const Duration(minutes: 90)),
        kind: DataKind.forecast,
        quality: DataQuality.estimated,
        methodVersion: 'open-meteo-best-match-v1',
      ),
    );
  }

  List<Object?> _list(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! List<Object?>) {
      throw FormatException('Falta la serie meteorológica $key.');
    }
    return value;
  }

  double? _numberOrNull(Object? value) {
    if (value == null) return null;
    if (value is! num || !value.isFinite) {
      throw const FormatException('Valor meteorológico inválido.');
    }
    return value.toDouble();
  }
}
