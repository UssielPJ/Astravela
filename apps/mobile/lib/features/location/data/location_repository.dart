import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/resilient_http_client.dart';
import '../../../core/storage/key_value_store.dart';
import '../domain/observer_location.dart';

abstract interface class LocationRepository implements LocationProvider {
  Future<List<ObserverLocation>> search(String query);
  Future<void> select(ObserverLocation location);
  Future<void> clear();
}

class OpenMeteoLocationRepository implements LocationRepository {
  OpenMeteoLocationRepository(this._store, this._httpClient);

  factory OpenMeteoLocationRepository.standard(KeyValueStore store) =>
      OpenMeteoLocationRepository(store, ResilientHttpClient(http.Client()));

  static const _selectedKey = 'location.selected.v1';
  final KeyValueStore _store;
  final ResilientHttpClient _httpClient;

  @override
  Future<ObserverLocation?> currentLocation() async {
    final encoded = await _store.readString(_selectedKey);
    if (encoded == null) return null;
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map<String, Object?>) return null;
      return ObserverLocation.fromJson(decoded);
    } on FormatException {
      await _store.remove(_selectedKey);
      return null;
    }
  }

  @override
  Future<List<ObserverLocation>> search(String query) async {
    final normalized = query.trim();
    if (normalized.length < 2) return const [];
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': normalized,
      'count': '8',
      'language': 'es',
      'format': 'json',
    });
    final response = await _httpClient.get(uri);
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Respuesta de geocodificación inválida.');
    }
    final results = decoded['results'];
    if (results == null) return const [];
    if (results is! List<Object?>) {
      throw const FormatException('Resultados de geocodificación inválidos.');
    }
    return results.map(_parseResult).toList(growable: false);
  }

  ObserverLocation _parseResult(Object? value) {
    if (value is! Map<String, Object?>) {
      throw const FormatException('Localidad de proveedor inválida.');
    }
    final id = value['id'];
    final name = value['name'];
    final latitude = value['latitude'];
    final longitude = value['longitude'];
    final timeZone = value['timezone'];
    if (id is! num ||
        name is! String ||
        latitude is! num ||
        longitude is! num ||
        timeZone is! String) {
      throw const FormatException('Faltan campos obligatorios de localidad.');
    }
    final admin = value['admin1'] as String?;
    final country = value['country'] as String?;
    final labelParts = <String>[
      name,
      if (admin != null && admin != name) admin,
      ?country,
    ];
    return ObserverLocation(
      id: 'open-meteo-$id',
      label: labelParts.join(', '),
      latitudeDegrees: latitude.toDouble(),
      longitudeDegrees: longitude.toDouble(),
      elevationMeters: (value['elevation'] as num?)?.toDouble(),
      ianaTimeZone: timeZone,
      countryCode: value['country_code'] as String?,
      adminArea: admin,
    );
  }

  @override
  Future<void> select(ObserverLocation location) =>
      _store.writeString(_selectedKey, jsonEncode(location.toJson()));

  @override
  Future<void> clear() => _store.remove(_selectedKey);
}
