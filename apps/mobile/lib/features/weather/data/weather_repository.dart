import 'dart:convert';

import '../../../core/storage/key_value_store.dart';
import '../../location/domain/observer_location.dart';
import '../domain/weather_models.dart';
import 'open_meteo_weather_client.dart';

abstract interface class WeatherRepository {
  Future<WeatherLoadResult> load(
    ObserverLocation location, {
    bool forceRefresh = false,
  });
}

class CachedWeatherRepository implements WeatherRepository {
  CachedWeatherRepository(this._remote, this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _cachePrefix = 'weather.forecast.v2.';
  final WeatherDataSource _remote;
  final KeyValueStore _store;
  final DateTime Function() _now;

  @override
  Future<WeatherLoadResult> load(
    ObserverLocation location, {
    bool forceRefresh = false,
  }) async {
    final cached = await _readCache(location.id);
    final validUntil = cached?.provenance.validUntil;
    final isFresh = validUntil != null && _now().toUtc().isBefore(validUntil);
    if (cached != null && isFresh && !forceRefresh) {
      return WeatherLoadResult(
        forecast: cached,
        freshness: WeatherFreshness.cached,
      );
    }
    try {
      final forecast = await _remote.fetch(location);
      await _store.writeString(
        _cacheKey(location.id),
        jsonEncode(forecast.toJson()),
      );
      return WeatherLoadResult(
        forecast: forecast,
        freshness: WeatherFreshness.live,
      );
    } on Exception catch (error) {
      if (cached == null) rethrow;
      return WeatherLoadResult(
        forecast: cached,
        freshness: WeatherFreshness.stale,
        refreshError: error.toString(),
      );
    }
  }

  Future<WeatherForecast?> _readCache(String locationId) async {
    final key = _cacheKey(locationId);
    final encoded = await _store.readString(key);
    if (encoded == null) return null;
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map<String, Object?>) return null;
      final forecast = WeatherForecast.fromJson(decoded);
      return forecast.locationId == locationId ? forecast : null;
    } on FormatException {
      await _store.remove(key);
      return null;
    }
  }

  String _cacheKey(String locationId) =>
      '$_cachePrefix${base64Url.encode(utf8.encode(locationId))}';
}
