import '../../../core/domain/data_provenance.dart';

class WeatherHour {
  const WeatherHour({
    required this.atUtc,
    required this.temperatureCelsius,
    required this.relativeHumidityPercent,
    required this.cloudCoverPercent,
    required this.cloudCoverLowPercent,
    required this.cloudCoverMidPercent,
    required this.cloudCoverHighPercent,
    required this.windSpeedKph,
    required this.windDirectionDegrees,
    required this.precipitationMillimeters,
    required this.visibilityMeters,
    required this.dewPointCelsius,
  });

  final DateTime atUtc;
  final double? temperatureCelsius;
  final double? relativeHumidityPercent;
  final double? cloudCoverPercent;
  final double? cloudCoverLowPercent;
  final double? cloudCoverMidPercent;
  final double? cloudCoverHighPercent;
  final double? windSpeedKph;
  final double? windDirectionDegrees;
  final double? precipitationMillimeters;
  final double? visibilityMeters;
  final double? dewPointCelsius;

  Map<String, Object?> toJson() => {
    'time': atUtc.toIso8601String(),
    'temperature_c': temperatureCelsius,
    'humidity_percent': relativeHumidityPercent,
    'cloud_percent': cloudCoverPercent,
    'cloud_low_percent': cloudCoverLowPercent,
    'cloud_mid_percent': cloudCoverMidPercent,
    'cloud_high_percent': cloudCoverHighPercent,
    'wind_kph': windSpeedKph,
    'wind_direction_degrees': windDirectionDegrees,
    'precipitation_mm': precipitationMillimeters,
    'visibility_m': visibilityMeters,
    'dew_point_c': dewPointCelsius,
  };

  factory WeatherHour.fromJson(Map<String, Object?> json) {
    final time = json['time'];
    if (time is! String) {
      throw const FormatException('Hora meteorológica inválida.');
    }
    return WeatherHour(
      atUtc: DateTime.parse(time).toUtc(),
      temperatureCelsius: _optionalDouble(json['temperature_c']),
      relativeHumidityPercent: _optionalDouble(json['humidity_percent']),
      cloudCoverPercent: _optionalDouble(json['cloud_percent']),
      cloudCoverLowPercent: _optionalDouble(json['cloud_low_percent']),
      cloudCoverMidPercent: _optionalDouble(json['cloud_mid_percent']),
      cloudCoverHighPercent: _optionalDouble(json['cloud_high_percent']),
      windSpeedKph: _optionalDouble(json['wind_kph']),
      windDirectionDegrees: _optionalDouble(json['wind_direction_degrees']),
      precipitationMillimeters: _optionalDouble(json['precipitation_mm']),
      visibilityMeters: _optionalDouble(json['visibility_m']),
      dewPointCelsius: _optionalDouble(json['dew_point_c']),
    );
  }
}

double? _optionalDouble(Object? value) {
  if (value == null) return null;
  if (value is! num || !value.isFinite) {
    throw const FormatException('Medición meteorológica inválida.');
  }
  return value.toDouble();
}

class WeatherForecast {
  const WeatherForecast({
    required this.locationId,
    required this.hours,
    required this.provenance,
  });

  final String locationId;
  final List<WeatherHour> hours;
  final DataProvenance provenance;

  Map<String, Object?> toJson() => {
    'location_id': locationId,
    'hours': hours.map((hour) => hour.toJson()).toList(growable: false),
    'retrieved_at': provenance.retrievedAt.toIso8601String(),
    'valid_until': provenance.validUntil?.toIso8601String(),
  };

  factory WeatherForecast.fromJson(Map<String, Object?> json) {
    final locationId = json['location_id'];
    final hours = json['hours'];
    final retrievedAt = json['retrieved_at'];
    if (locationId is! String ||
        hours is! List<Object?> ||
        retrievedAt is! String) {
      throw const FormatException('Pronóstico almacenado inválido.');
    }
    final retrieved = DateTime.parse(retrievedAt).toUtc();
    final validUntilValue = json['valid_until'];
    return WeatherForecast(
      locationId: locationId,
      hours: hours
          .map(
            (hour) => WeatherHour.fromJson(
              (hour as Map<Object?, Object?>).cast<String, Object?>(),
            ),
          )
          .toList(growable: false),
      provenance: DataProvenance(
        sourceName: 'Open-Meteo',
        sourceUrl: Uri.parse('https://open-meteo.com/'),
        retrievedAt: retrieved,
        validUntil: validUntilValue is String
            ? DateTime.parse(validUntilValue).toUtc()
            : null,
        kind: DataKind.forecast,
        quality: DataQuality.estimated,
        methodVersion: 'open-meteo-best-match-v1',
      ),
    );
  }
}

enum WeatherFreshness { live, cached, stale }

class WeatherLoadResult {
  const WeatherLoadResult({
    required this.forecast,
    required this.freshness,
    this.refreshError,
  });

  final WeatherForecast forecast;
  final WeatherFreshness freshness;
  final String? refreshError;
}
