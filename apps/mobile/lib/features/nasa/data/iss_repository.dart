import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:satellite_observer/satellite_observer.dart' as satellite;

import '../../../core/network/resilient_http_client.dart';
import '../../../core/storage/key_value_store.dart';
import '../../location/domain/observer_location.dart';
import '../domain/space_models.dart';

abstract interface class IssRepository {
  Future<SpaceLoadResult<IssElements>> loadElements({
    bool forceRefresh = false,
  });
}

class CachedCelestrakIssRepository implements IssRepository {
  CachedCelestrakIssRepository(
    this._http,
    this._store, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const _cacheKey = 'nasa.celestrak.iss-25544.omm.v1';
  static const _ttl = Duration(hours: 2);
  static const _userAgent =
      'Astravela/1.0 ISS client (github.com/UssielPJ/Astravela)';

  final ResilientHttpClient _http;
  final KeyValueStore _store;
  final DateTime Function() _now;

  @override
  Future<SpaceLoadResult<IssElements>> loadElements({
    bool forceRefresh = false,
  }) async {
    final cached = await _readCache();
    final now = _now().toUtc();
    // Manual refresh must also respect the provider's two-hour cadence.
    if (cached != null && now.isBefore(cached.validUntilUtc)) {
      return SpaceLoadResult(value: cached, freshness: SpaceFreshness.cached);
    }
    try {
      final response = await _http.get(
        Uri.parse(
          'https://celestrak.org/NORAD/elements/gp.php?CATNR=25544&FORMAT=CSV',
        ),
        headers: const {
          'Accept': 'text/csv',
          'Accept-Encoding': 'gzip',
          'User-Agent': _userAgent,
        },
      );
      final elements = parseCelestrakCsv(response.body, fetchedAtUtc: now);
      await _store.writeString(_cacheKey, jsonEncode(elements.toJson()));
      return SpaceLoadResult(value: elements, freshness: SpaceFreshness.live);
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
        'No fue posible consultar los elementos orbitales de la ISS.',
      );
    }
  }

  IssElements parseCelestrakCsv(
    String source, {
    required DateTime fetchedAtUtc,
  }) {
    final rows = const CsvToListConverter(
      shouldParseNumbers: false,
      eol: '\n',
    ).convert(source.replaceAll('\r\n', '\n').trim());
    if (rows.length != 2 || rows[0].length != rows[1].length) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'CelesTrak devolvió un CSV OMM inesperado.',
      );
    }
    final record = <String, String>{};
    for (var index = 0; index < rows[0].length; index++) {
      record['${rows[0][index]}'.trim()] = '${rows[1][index]}'.trim();
    }
    final epochRaw = _required(record, 'EPOCH');
    final epoch = DateTime.tryParse(
      RegExp(r'(Z|[+-]\d\d:\d\d)$').hasMatch(epochRaw)
          ? epochRaw
          : '${epochRaw}Z',
    )?.toUtc();
    final catalogId = int.tryParse(_required(record, 'NORAD_CAT_ID'));
    if (epoch == null || catalogId != 25544) {
      throw const SpaceDataException(
        SpaceFailureKind.invalidPayload,
        'CelesTrak no devolvió la ISS NORAD 25544 con una época UTC válida.',
      );
    }
    final result = IssElements(
      objectName: _required(record, 'OBJECT_NAME'),
      objectId: _required(record, 'OBJECT_ID'),
      noradCatalogId: catalogId!,
      epochUtc: epoch,
      meanMotionRevPerDay: _number(record, 'MEAN_MOTION'),
      eccentricity: _number(record, 'ECCENTRICITY'),
      inclinationDegrees: _number(record, 'INCLINATION'),
      raanDegrees: _number(record, 'RA_OF_ASC_NODE'),
      argumentOfPericenterDegrees: _number(record, 'ARG_OF_PERICENTER'),
      meanAnomalyDegrees: _number(record, 'MEAN_ANOMALY'),
      bStar: _number(record, 'BSTAR'),
      meanMotionDotRevPerDay2: _number(record, 'MEAN_MOTION_DOT'),
      meanMotionDdotRevPerDay3: _number(record, 'MEAN_MOTION_DDOT'),
      fetchedAtUtc: fetchedAtUtc.toUtc(),
      validUntilUtc: fetchedAtUtc.toUtc().add(_ttl),
    );
    _validateElements(result);
    return result;
  }

  Future<IssElements?> _readCache() async {
    final raw = await _store.readString(_cacheKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) throw const FormatException();
      final elements = IssElements.fromJson(decoded);
      _validateElements(elements);
      return elements;
    } on Exception {
      await _store.remove(_cacheKey);
      return null;
    }
  }
}

class IssPropagationService {
  const IssPropagationService();

  static const maximumElementAge = Duration(days: 3);

  IssSnapshot calculate({
    required IssElements elements,
    required DateTime atUtc,
    ObserverLocation? observer,
  }) {
    final instant = atUtc.toUtc();
    final age = elements.ageAt(instant);
    if (age > maximumElementAge || age < const Duration(minutes: -5)) {
      throw const SpaceDataException(
        SpaceFailureKind.staleElements,
        'Los elementos orbitales son demasiado antiguos para propagar la ISS.',
      );
    }
    final meanElements = satellite.GpElements.fromMeanElements(
      epoch: elements.epochUtc,
      inclinationDeg: elements.inclinationDegrees,
      raanDeg: elements.raanDegrees,
      eccentricity: elements.eccentricity,
      argPerigeeDeg: elements.argumentOfPericenterDegrees,
      meanAnomalyDeg: elements.meanAnomalyDegrees,
      meanMotionRevPerDay: elements.meanMotionRevPerDay,
      bStar: elements.bStar,
      meanMotionDotRevPerDay2: elements.meanMotionDotRevPerDay2,
      meanMotionDdotRevPerDay3: elements.meanMotionDdotRevPerDay3,
      name: elements.objectName,
    );
    final engine = satellite.Sgp4Engine(meanElements);
    final station = satellite.Observer(
      latitudeDeg: observer?.latitudeDegrees ?? 0,
      longitudeDeg: observer?.longitudeDegrees ?? 0,
      altitudeMeters: observer?.elevationMeters ?? 0,
    );
    final calculator = satellite.SatelliteObserver(
      elements: meanElements,
      observer: station,
      engine: engine,
    );
    final eci = calculator.propagate(instant);
    final subPoint = calculator.subPointAt(instant);
    final start = instant.subtract(const Duration(minutes: 45));
    final track = <IssTrackPoint>[];
    for (var step = 0; step <= 68; step++) {
      final time = start.add(Duration(minutes: step * 2));
      final point = calculator.subPointAt(time);
      track.add(
        IssTrackPoint(
          atUtc: time,
          latitudeDegrees: point.latitudeDeg,
          longitudeDegrees: point.longitudeDeg,
          altitudeKilometers: point.altitudeKm,
        ),
      );
    }

    final predictions = <IssPassPrediction>[];
    final requestedEnd = instant.add(const Duration(hours: 48));
    final validEnd = elements.epochUtc.add(maximumElementAge);
    if (observer != null) {
      final visible = calculator.visiblePasses(
        from: instant,
        to: requestedEnd.isBefore(validEnd) ? requestedEnd : validEnd,
        minElevationDeg: 0,
        twilight: satellite.TwilightPhase.civil,
      );
      for (final item in visible.take(6)) {
        predictions.add(
          IssPassPrediction(
            riseUtc: item.pass.rise.utc,
            culminationUtc: item.pass.culmination.utc,
            setUtc: item.pass.set.utc,
            riseAzimuthDegrees: item.pass.rise.lookAngle.azimuthDeg,
            maximumElevationDegrees: item.pass.peakElevationDeg,
            duration: item.pass.duration,
            potentiallyVisible: item.isVisible,
          ),
        );
      }
    }
    return IssSnapshot(
      elements: elements,
      calculatedAtUtc: instant,
      position: IssTrackPoint(
        atUtc: instant,
        latitudeDegrees: subPoint.latitudeDeg,
        longitudeDegrees: subPoint.longitudeDeg,
        altitudeKilometers: subPoint.altitudeKm,
      ),
      speedKilometersPerHour: eci.velocity.magnitude * 3600,
      temePositionKilometers: IssVector(
        eci.position.x,
        eci.position.y,
        eci.position.z,
      ),
      temeVelocityKilometersPerSecond: IssVector(
        eci.velocity.x,
        eci.velocity.y,
        eci.velocity.z,
      ),
      track: List.unmodifiable(track),
      passes: List.unmodifiable(predictions),
      observerLabel: observer?.label,
      observerTimeZone: observer?.ianaTimeZone,
    );
  }
}

String _required(Map<String, String> record, String key) {
  final value = record[key];
  if (value == null || value.isEmpty) {
    throw SpaceDataException(
      SpaceFailureKind.invalidPayload,
      'CelesTrak omitió el campo OMM $key.',
    );
  }
  return value;
}

double _number(Map<String, String> record, String key) {
  final value = double.tryParse(_required(record, key));
  if (value == null || !value.isFinite) {
    throw SpaceDataException(
      SpaceFailureKind.invalidPayload,
      'CelesTrak devolvió $key fuera de formato.',
    );
  }
  return value;
}

void _validateElements(IssElements value) {
  if (value.noradCatalogId != 25544 ||
      value.meanMotionRevPerDay <= 0 ||
      value.eccentricity < 0 ||
      value.eccentricity >= 1 ||
      value.inclinationDegrees < 0 ||
      value.inclinationDegrees > 180) {
    throw const SpaceDataException(
      SpaceFailureKind.invalidPayload,
      'Los elementos OMM de la ISS no superaron la validación física.',
    );
  }
}
