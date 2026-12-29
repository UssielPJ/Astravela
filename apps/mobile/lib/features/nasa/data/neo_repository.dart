import 'dart:async';
import 'dart:convert';

import '../../../core/network/resilient_http_client.dart';
import '../../../core/storage/key_value_store.dart';
import '../domain/space_models.dart';

abstract interface class NeoRepository {
  Future<SpaceLoadResult<NeoCatalog>> load({bool forceRefresh = false});
}

class CachedJplNeoRepository implements NeoRepository {
  CachedJplNeoRepository(this._http, this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const expectedVersion = '1.5';
  static const _cacheKey = 'nasa.jpl.cad.v1';
  static const _ttl = Duration(hours: 6);
  static const _userAgent =
      'Astravela/1.0 NEO client (github.com/UssielPJ/Astravela)';

  final ResilientHttpClient _http;
  final KeyValueStore _store;
  final DateTime Function() _now;
  Future<SpaceLoadResult<NeoCatalog>>? _inFlight;

  @override
  Future<SpaceLoadResult<NeoCatalog>> load({bool forceRefresh = false}) =>
      _inFlight ??= _load(forceRefresh: forceRefresh).whenComplete(() {
        _inFlight = null;
      });

  Future<SpaceLoadResult<NeoCatalog>> _load({
    required bool forceRefresh,
  }) async {
    final cached = await _readCache();
    final now = _now().toUtc();
    if (!forceRefresh && cached != null && now.isBefore(cached.validUntilUtc)) {
      return SpaceLoadResult(value: cached, freshness: SpaceFreshness.cached);
    }
    try {
      final uri = Uri.https('ssd-api.jpl.nasa.gov', '/cad.api', {
        'date-min': 'now',
        'date-max': '+30',
        'dist-max': '0.05',
        'body': 'Earth',
        'neo': 'true',
        'diameter': 'true',
        'fullname': 'true',
        'limit': '20',
        'sort': 'date',
      });
      final response = await _http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Accept-Encoding': 'gzip',
          'User-Agent': _userAgent,
        },
      );
      final catalog = parseResponse(response.body, fetchedAtUtc: now);
      await _store.writeString(_cacheKey, jsonEncode(catalog.toJson()));
      return SpaceLoadResult(value: catalog, freshness: SpaceFreshness.live);
    } on Exception catch (error) {
      if (cached != null) {
        return SpaceLoadResult(
          value: cached,
          freshness: SpaceFreshness.stale,
          refreshError: error.toString(),
        );
      }
      if (error is SpaceDataException) rethrow;
      if (error is NetworkException) {
        throw SpaceDataException(
          error.statusCode == 429
              ? SpaceFailureKind.rateLimited
              : SpaceFailureKind.network,
          error.message,
        );
      }
      throw const SpaceDataException(
        SpaceFailureKind.unavailable,
        'No fue posible consultar los acercamientos NEO de JPL.',
      );
    }
  }

  NeoCatalog parseResponse(String source, {required DateTime fetchedAtUtc}) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, Object?>) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'JPL CAD devolvió un documento no válido.',
      );
    }
    final signature = decoded['signature'];
    if (signature is! Map<String, Object?>) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'JPL CAD omitió la firma de procedencia.',
      );
    }
    final version = signature['version'];
    final provider = signature['source'];
    if (version != expectedVersion || provider is! String) {
      throw SpaceDataException(
        SpaceFailureKind.unsupportedSchema,
        'La versión de JPL CAD no coincide con $expectedVersion.',
      );
    }
    final count = decoded['count'];
    if (count is! num || count < 0) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'JPL CAD devolvió un conteo inválido.',
      );
    }
    final fieldsRaw = decoded['fields'];
    final dataRaw = decoded['data'];
    if (count == 0 && fieldsRaw == null && dataRaw == null) {
      return NeoCatalog(
        apiVersion: version as String,
        source: provider,
        fetchedAtUtc: fetchedAtUtc.toUtc(),
        validUntilUtc: fetchedAtUtc.toUtc().add(_ttl),
        approaches: const [],
      );
    }
    if (fieldsRaw is! List<Object?> || dataRaw is! List<Object?>) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'JPL CAD omitió campos o filas.',
      );
    }
    final fields = fieldsRaw.map((item) => '$item').toList(growable: false);
    const required = {
      'des',
      'orbit_id',
      'jd',
      'cd',
      'dist',
      'dist_min',
      'dist_max',
      'v_rel',
      't_sigma_f',
    };
    if (!fields.toSet().containsAll(required)) {
      throw const SpaceDataException(
        SpaceFailureKind.unsupportedSchema,
        'JPL CAD cambió los campos requeridos.',
      );
    }
    final approaches = <NeoApproach>[];
    for (final rowRaw in dataRaw) {
      if (rowRaw is! List<Object?> || rowRaw.length != fields.length) {
        throw const SpaceDataException(
          SpaceFailureKind.invalidPayload,
          'JPL CAD devolvió una fila incompleta.',
        );
      }
      final row = <String, Object?>{
        for (var index = 0; index < fields.length; index++)
          fields[index]: rowRaw[index],
      };
      approaches.add(_parseApproach(row));
    }
    approaches.sort((a, b) => a.julianDateTdb.compareTo(b.julianDateTdb));
    return NeoCatalog(
      apiVersion: version as String,
      source: provider,
      fetchedAtUtc: fetchedAtUtc.toUtc(),
      validUntilUtc: fetchedAtUtc.toUtc().add(_ttl),
      approaches: List.unmodifiable(approaches),
    );
  }

  NeoApproach _parseApproach(Map<String, Object?> row) {
    final nominal = _number(row, 'dist');
    final minimum = _number(row, 'dist_min');
    final maximum = _number(row, 'dist_max');
    if (minimum > nominal || nominal > maximum || minimum < 0) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'JPL CAD devolvió un intervalo de distancia incoherente.',
      );
    }
    return NeoApproach(
      designation: _string(row, 'des'),
      orbitId: _string(row, 'orbit_id'),
      julianDateTdb: _number(row, 'jd'),
      closeApproachTdb: _string(row, 'cd'),
      distanceAu: nominal,
      minimumDistanceAu: minimum,
      maximumDistanceAu: maximum,
      relativeVelocityKilometersPerSecond: _number(row, 'v_rel'),
      timeUncertainty3Sigma: _string(row, 't_sigma_f'),
      absoluteMagnitude: _optionalNumber(row['h']),
      diameterKilometers: _optionalNumber(row['diameter']),
      diameterSigmaKilometers: _optionalNumber(row['diameter_sigma']),
      fullName: _optionalString(row['fullname']),
    );
  }

  Future<NeoCatalog?> _readCache() async {
    final raw = await _store.readString(_cacheKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) throw const FormatException();
      final catalog = NeoCatalog.fromJson(decoded);
      return catalog.apiVersion == expectedVersion ? catalog : null;
    } on Exception {
      await _store.remove(_cacheKey);
      return null;
    }
  }
}

String _string(Map<String, Object?> row, String key) {
  final value = row[key];
  if (value is! String || value.trim().isEmpty) {
    throw SpaceDataException(
      SpaceFailureKind.invalidPayload,
      'JPL CAD omitió el campo $key.',
    );
  }
  return value.trim();
}

String? _optionalString(Object? value) {
  if (value is! String || value.trim().isEmpty) return null;
  return value.trim();
}

double _number(Map<String, Object?> row, String key) {
  final value = _optionalNumber(row[key]);
  if (value == null) {
    throw SpaceDataException(
      SpaceFailureKind.invalidPayload,
      'JPL CAD devolvió $key fuera de formato.',
    );
  }
  return value;
}

double? _optionalNumber(Object? value) {
  if (value == null) return null;
  final number = value is num ? value.toDouble() : double.tryParse('$value');
  return number != null && number.isFinite ? number : null;
}
