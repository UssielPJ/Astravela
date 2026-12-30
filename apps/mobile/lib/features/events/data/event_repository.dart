import 'dart:convert';

import 'package:astronomia/solstice.dart' as solstice;

import '../../../core/domain/data_provenance.dart';
import '../../../core/storage/key_value_store.dart';
import '../../astronomy/domain/astronomy_engine.dart';
import '../../astronomy/domain/geocentric_ephemeris.dart';
import '../../location/domain/observer_location.dart';
import '../domain/astronomical_event.dart';
import '../domain/lunar_phase_calculator.dart';
import '../domain/planetary_event_search.dart';

class EventProviderResult {
  const EventProviderResult({
    required this.events,
    required this.providerId,
    required this.retrievedAt,
  });

  final List<AstronomicalEvent> events;
  final String providerId;
  final DateTime retrievedAt;
}

abstract interface class AstronomicalEventProvider {
  String get providerId;

  Future<EventProviderResult> eventsBetween(DateTime startUtc, DateTime endUtc);
}

class LocalCalculatedEventProvider implements AstronomicalEventProvider {
  const LocalCalculatedEventProvider({
    this.phaseCalculator = const LunarPhaseCalculator(),
    this.now,
  });

  final LunarPhaseCalculator phaseCalculator;
  final DateTime Function()? now;

  @override
  String get providerId => 'meeus-local-events-v1';

  @override
  Future<EventProviderResult> eventsBetween(
    DateTime startUtc,
    DateTime endUtc,
  ) async {
    final retrievedAt = (now?.call() ?? DateTime.now()).toUtc();
    final events = <AstronomicalEvent>[
      ...phaseCalculator
          .between(startUtc, endUtc)
          .map((phase) => _lunarEvent(phase, retrievedAt)),
      ..._seasonEvents(startUtc, endUtc, retrievedAt),
    ]..sort((a, b) => a.sortInstantUtc.compareTo(b.sortInstantUtc));
    return EventProviderResult(
      events: List.unmodifiable(events),
      providerId: providerId,
      retrievedAt: retrievedAt,
    );
  }

  AstronomicalEvent _lunarEvent(
    PrincipalPhaseInstant instant,
    DateTime retrievedAt,
  ) {
    final phase = instant.phase;
    final label = switch (phase) {
      PrincipalLunarPhase.newMoon => 'Luna nueva',
      PrincipalLunarPhase.firstQuarter => 'Cuarto creciente',
      PrincipalLunarPhase.fullMoon => 'Luna llena',
      PrincipalLunarPhase.lastQuarter => 'Cuarto menguante',
    };
    final minute = instant.atUtc.toIso8601String().substring(0, 16);
    return AstronomicalEvent(
      id: 'local:lunar-phase:${phase.name}:$minute',
      type: AstronomicalEventType.lunarPhase,
      subtype: phase.name,
      title: label,
      description: 'Instante geocéntrico calculado de la fase lunar principal. La fase es global; la Luna puede estar bajo el horizonte local en ese momento.',
      celestialBodies: const ['Moon', 'Sun'],
      maximumUtc: instant.atUtc,
      presentationTimeZone: 'Etc/UTC',
      temporalPrecision: EventTemporalPrecision.minute,
      geographicScope: EventGeographicScope.global,
      localVisibility: EventLocalVisibility.unknown,
      importance:
          phase == PrincipalLunarPhase.fullMoon ||
              phase == PrincipalLunarPhase.newMoon
          ? EventImportance.notable
          : EventImportance.routine,
      status: _statusFor(instant.atUtc, retrievedAt),
      provenance: DataProvenance(
        sourceName: 'Cálculo local Meeus, capítulo 49',
        sourceUrl: Uri.parse('https://aa.usno.navy.mil/data/MoonPhases'),
        retrievedAt: retrievedAt,
        validUntil: DateTime.utc(instant.atUtc.year + 2),
        kind: DataKind.calculated,
        quality: DataQuality.verified,
        methodVersion: LunarPhaseCalculator.methodVersion,
      ),
      sourceUpdatedAt: retrievedAt,
      validUntil: DateTime.utc(instant.atUtc.year + 2),
      catalogVersion: 'local-events-v1',
      uncertainty: EventUncertainty.low,
      details: LunarPhaseEventDetails(phase),
    );
  }

  Iterable<AstronomicalEvent> _seasonEvents(
    DateTime startUtc,
    DateTime endUtc,
    DateTime retrievedAt,
  ) sync* {
    for (var year = startUtc.year - 1; year <= endUtc.year + 1; year++) {
      final values = <(EarthSeason, double)>[
        (EarthSeason.marchEquinox, solstice.march(year)),
        (EarthSeason.juneSolstice, solstice.june(year)),
        (EarthSeason.septemberEquinox, solstice.september(year)),
        (EarthSeason.decemberSolstice, solstice.december(year)),
      ];
      for (final (season, jde) in values) {
        final at = _jdeToUtc(jde);
        if (at.isBefore(startUtc.toUtc()) || !at.isBefore(endUtc.toUtc())) {
          continue;
        }
        final label = switch (season) {
          EarthSeason.marchEquinox => 'Equinoccio de marzo',
          EarthSeason.juneSolstice => 'Solsticio de junio',
          EarthSeason.septemberEquinox => 'Equinoccio de septiembre',
          EarthSeason.decemberSolstice => 'Solsticio de diciembre',
        };
        yield AstronomicalEvent(
          id: 'local:season:${season.name}:$year',
          type: AstronomicalEventType.season,
          subtype: season.name,
          title: label,
          description: 'Instante geocéntrico calculado del cambio de estación astronómica. Las estaciones son opuestas entre hemisferios.',
          celestialBodies: const ['Earth', 'Sun'],
          maximumUtc: at,
          presentationTimeZone: 'Etc/UTC',
          temporalPrecision: EventTemporalPrecision.minute,
          geographicScope: EventGeographicScope.global,
          localVisibility: EventLocalVisibility.global,
          importance: EventImportance.major,
          status: _statusFor(at, retrievedAt),
          provenance: DataProvenance(
            sourceName: 'Cálculo local Meeus, capítulo 27',
            sourceUrl: Uri.parse('https://aa.usno.navy.mil/data/EarthSeasons'),
            retrievedAt: retrievedAt,
            validUntil: DateTime.utc(year + 2),
            kind: DataKind.calculated,
            quality: DataQuality.verified,
            methodVersion: 'meeus-ch27-seasons-v1',
          ),
          sourceUpdatedAt: retrievedAt,
          validUntil: DateTime.utc(year + 2),
          catalogVersion: 'local-events-v1',
          uncertainty: EventUncertainty.low,
          details: SeasonEventDetails(season),
        );
      }
    }
  }

  AstronomicalEventStatus _statusFor(DateTime at, DateTime now) =>
      at.isBefore(now)
      ? AstronomicalEventStatus.completed
      : AstronomicalEventStatus.scheduled;

  DateTime _jdeToUtc(double jde) {
    var utc = DateTime.fromMillisecondsSinceEpoch(
      ((jde - 2440587.5) * Duration.millisecondsPerDay).round(),
      isUtc: true,
    );
    final year = utc.year + (utc.month - 0.5) / 12;
    final t = year - 2000;
    final deltaT = 62.92 + 0.32217 * t + 0.005589 * t * t;
    return utc.subtract(Duration(milliseconds: (deltaT * 1000).round()));
  }
}

class PlanetaryCalculatedEventProvider implements AstronomicalEventProvider {
  PlanetaryCalculatedEventProvider(this.engine, {this.now});

  final AstronomyEngine engine;
  final DateTime Function()? now;

  @override
  String get providerId => 'meeus-geocentric-planetary-events-v1';

  @override
  Future<EventProviderResult> eventsBetween(
    DateTime startUtc,
    DateTime endUtc,
  ) async {
    final retrieved = (now?.call() ?? DateTime.now()).toUtc();
    if (engine is! GeocentricEphemeris) {
      return EventProviderResult(
        events: const [],
        providerId: providerId,
        retrievedAt: retrieved,
      );
    }
    final search = PlanetaryEventSearch(engine as GeocentricEphemeris);
    final candidates = <PlanetaryEventInstant>[];
    final definitions =
        <(PlanetaryPhenomenon, SolarSystemBody, SolarSystemBody)>[
          (
            PlanetaryPhenomenon.longitudeConjunction,
            SolarSystemBody.venus,
            SolarSystemBody.jupiter,
          ),
          (
            PlanetaryPhenomenon.longitudeConjunction,
            SolarSystemBody.moon,
            SolarSystemBody.jupiter,
          ),
          (
            PlanetaryPhenomenon.longitudeOpposition,
            SolarSystemBody.sun,
            SolarSystemBody.mars,
          ),
          (
            PlanetaryPhenomenon.longitudeOpposition,
            SolarSystemBody.sun,
            SolarSystemBody.jupiter,
          ),
          (
            PlanetaryPhenomenon.greatestElongation,
            SolarSystemBody.sun,
            SolarSystemBody.mercury,
          ),
          (
            PlanetaryPhenomenon.greatestElongation,
            SolarSystemBody.sun,
            SolarSystemBody.venus,
          ),
        ];
    for (final (kind, first, second) in definitions) {
      try {
        candidates.addAll(
          search.search(
            kind: kind,
            first: first,
            second: second,
            startUtc: startUtc,
            endUtc: endUtc,
          ),
        );
      } on ArgumentError {
        // A bounded query outside the validated engine scope remains unavailable.
      }
    }
    final events =
        candidates
            .map((item) => _event(item, retrieved))
            .toList(growable: false)
          ..sort((a, b) => a.sortInstantUtc.compareTo(b.sortInstantUtc));
    return EventProviderResult(
      events: List.unmodifiable(events),
      providerId: providerId,
      retrievedAt: retrieved,
    );
  }

  AstronomicalEvent _event(PlanetaryEventInstant item, DateTime retrieved) {
    final title = switch (item.kind) {
      PlanetaryPhenomenon.longitudeConjunction => 'Conjunción en longitud',
      PlanetaryPhenomenon.longitudeOpposition => 'Oposición en longitud',
      PlanetaryPhenomenon.closestApproach => 'Mínima separación aparente',
      PlanetaryPhenomenon.greatestElongation => 'Máxima elongación',
    };
    return AstronomicalEvent(
      id: item.id,
      type: item.kind == PlanetaryPhenomenon.closestApproach
          ? AstronomicalEventType.angularApproach
          : item.kind == PlanetaryPhenomenon.longitudeConjunction
          ? AstronomicalEventType.conjunction
          : AstronomicalEventType.planetaryOpportunity,
      subtype: item.kind.name,
      title: '$title · ${item.first.name} / ${item.second.name}',
      description:
          'Candidato geocéntrico calculado. La conjunción en longitud '
          'no equivale necesariamente al mínimo de separación aparente.',
      celestialBodies: [item.first.name, item.second.name],
      maximumUtc: item.atUtc,
      presentationTimeZone: 'Etc/UTC',
      temporalPrecision: item.kind == PlanetaryPhenomenon.greatestElongation
          ? EventTemporalPrecision.hour
          : EventTemporalPrecision.minute,
      geographicScope: EventGeographicScope.global,
      localVisibility: EventLocalVisibility.unknown,
      importance: EventImportance.notable,
      status: item.atUtc.isBefore(retrieved)
          ? AstronomicalEventStatus.completed
          : AstronomicalEventStatus.scheduled,
      provenance: DataProvenance(
        sourceName: 'Astronomia / Meeus / VSOP87B',
        sourceUrl: Uri.parse('https://pub.dev/packages/astronomia'),
        retrievedAt: retrieved,
        validUntil: DateTime.utc(item.atUtc.year + 1),
        kind: DataKind.calculated,
        quality: DataQuality.estimated,
        methodVersion: item.engineVersion,
      ),
      sourceUpdatedAt: retrieved,
      validUntil: DateTime.utc(item.atUtc.year + 1),
      catalogVersion: PlanetaryEventSearch.methodVersion,
      uncertainty: EventUncertainty.medium,
      details: PlanetaryEventDetails(
        phenomenon: item.kind.name,
        firstBody: item.first.name,
        secondBody: item.second.name,
        separationDegrees: item.separationDegrees,
        signedLongitudeDifferenceDegrees: item.signedLongitudeDifferenceDegrees,
        calculationVersion: item.engineVersion,
      ),
    );
  }
}

class ImoMeteorShowerProvider implements AstronomicalEventProvider {
  const ImoMeteorShowerProvider();

  static final _source = Uri.parse(
    'https://www.imo.net/files/data/calendar/cal2027.pdf',
  );

  @override
  String get providerId => 'imo-meteor-calendar-2027-extract-v1';

  @override
  Future<EventProviderResult> eventsBetween(
    DateTime startUtc,
    DateTime endUtc,
  ) async {
    final retrievedAt = DateTime.utc(2026, 12, 23);
    final events = _entries
        .map((entry) => _event(entry, retrievedAt))
        .where(
          (event) =>
              event.endUtc!.isAfter(startUtc.toUtc()) &&
              event.startUtc!.isBefore(endUtc.toUtc()),
        )
        .toList(growable: false);
    return EventProviderResult(
      events: events,
      providerId: providerId,
      retrievedAt: retrievedAt,
    );
  }

  AstronomicalEvent _event(_MeteorShowerEntry value, DateTime retrievedAt) {
    return AstronomicalEvent(
      id: 'imo:2027:${value.code.toLowerCase()}',
      type: AstronomicalEventType.meteorShower,
      subtype: value.code,
      title: value.name,
      description: 'Lluvia incluida como extracto breve del calendario IMO 2027. La ZHR es una tasa cenital ideal de referencia, no la cantidad que verá una persona.',
      celestialBodies: const ['Meteoroid stream', 'Earth'],
      startUtc: value.startUtc,
      maximumUtc: value.maximumUtc,
      endUtc: value.endUtc,
      presentationTimeZone: 'Etc/UTC',
      temporalPrecision: value.hasTimedMaximum
          ? EventTemporalPrecision.hour
          : EventTemporalPrecision.day,
      geographicScope: EventGeographicScope.global,
      localVisibility: EventLocalVisibility.unknown,
      importance: EventImportance.major,
      status: value.endUtc.isBefore(DateTime.now().toUtc())
          ? AstronomicalEventStatus.completed
          : AstronomicalEventStatus.scheduled,
      provenance: DataProvenance(
        sourceName: 'International Meteor Organization (IMO)',
        sourceUrl: _source,
        retrievedAt: retrievedAt,
        validUntil: DateTime.utc(2028, 2),
        kind: DataKind.forecast,
        quality: DataQuality.verified,
        methodVersion: providerId,
      ),
      sourceUpdatedAt: DateTime.utc(2026, 7, 6),
      validUntil: DateTime.utc(2028, 2),
      catalogVersion: 'IMO Meteor Shower Calendar 2027, 37th edition',
      uncertainty: EventUncertainty.medium,
      details: MeteorShowerEventDetails(
        iauCode: value.code,
        radiantRightAscensionDegrees: value.raDegrees,
        radiantDeclinationDegrees: value.decDegrees,
        referenceZhr: value.zhr,
        zhrQualifier: value.zhrQualifier,
        catalogEdition: 'IMO Meteor Shower Calendar 2027',
      ),
      localAssessmentNote: 'Radiante y geometría local aún no validados para esta integración; consulta la ficha sin interpretar ZHR como tasa personal.',
    );
  }

  static final _entries = <_MeteorShowerEntry>[
    _MeteorShowerEntry(
      code: '010 QUA',
      name: 'Cuadrántidas',
      startUtc: DateTime.utc(2026, 12, 28),
      endUtc: DateTime.utc(2027, 1, 13),
      maximumUtc: DateTime.utc(2027, 1, 4, 12),
      raDegrees: 230,
      decDegrees: 49,
      zhr: 80,
      zhrQualifier: '+',
    ),
    _MeteorShowerEntry(
      code: '006 LYR',
      name: 'Líridas de abril',
      startUtc: DateTime.utc(2027, 4, 14),
      endUtc: DateTime.utc(2027, 5, 1),
      maximumUtc: DateTime.utc(2027, 4, 23, 12),
      raDegrees: 271,
      decDegrees: 34,
      zhr: 18,
    ),
    _MeteorShowerEntry(
      code: '031 ETA',
      name: 'Eta Acuáridas',
      startUtc: DateTime.utc(2027, 4, 19),
      endUtc: DateTime.utc(2027, 5, 29),
      maximumUtc: DateTime.utc(2027, 5, 6, 12),
      raDegrees: 338,
      decDegrees: -1,
      zhr: 50,
    ),
    _MeteorShowerEntry(
      code: '007 PER',
      name: 'Perseidas',
      startUtc: DateTime.utc(2027, 7, 17),
      endUtc: DateTime.utc(2027, 8, 25),
      maximumUtc: DateTime.utc(2027, 8, 13, 9),
      raDegrees: 48,
      decDegrees: 58,
      zhr: 110,
      zhrQualifier: '+',
      hasTimedMaximum: true,
    ),
    _MeteorShowerEntry(
      code: '004 GEM',
      name: 'Gemínidas',
      startUtc: DateTime.utc(2027, 12, 4),
      endUtc: DateTime.utc(2027, 12, 21),
      maximumUtc: DateTime.utc(2027, 12, 14, 12),
      raDegrees: 112,
      decDegrees: 33,
      zhr: 150,
    ),
  ];
}

class _MeteorShowerEntry {
  const _MeteorShowerEntry({
    required this.code,
    required this.name,
    required this.startUtc,
    required this.endUtc,
    required this.maximumUtc,
    required this.raDegrees,
    required this.decDegrees,
    required this.zhr,
    this.zhrQualifier,
    this.hasTimedMaximum = false,
  });

  final String code;
  final String name;
  final DateTime startUtc;
  final DateTime endUtc;
  final DateTime maximumUtc;
  final double raDegrees;
  final double decDegrees;
  final int zhr;
  final String? zhrQualifier;
  final bool hasTimedMaximum;
}

class EventQueryResult {
  const EventQueryResult({
    required this.events,
    required this.isStale,
    required this.providerErrors,
  });

  final List<AstronomicalEvent> events;
  final bool isStale;
  final List<String> providerErrors;
}

abstract interface class EventRepository {
  Future<EventQueryResult> query(
    DateTime startUtc,
    DateTime endUtc, {
    bool forceRefresh = false,
  });

  Future<AstronomicalEvent?> findById(String id);
}

class CachedEventRepository implements EventRepository {
  CachedEventRepository(this.providers, this.store);

  static const _cacheKey = 'astravela.events.cache.v1';
  final List<AstronomicalEventProvider> providers;
  final KeyValueStore store;

  @override
  Future<EventQueryResult> query(
    DateTime startUtc,
    DateTime endUtc, {
    bool forceRefresh = false,
  }) async {
    final cached = await _readCache();
    final errors = <String>[];
    final fresh = <AstronomicalEvent>[];
    for (final provider in providers) {
      try {
        final result = await provider.eventsBetween(startUtc, endUtc);
        fresh.addAll(result.events);
      } on Exception catch (error) {
        errors.add('${provider.providerId}: $error');
      }
    }
    final merged = mergeEvents([...cached, ...fresh]);
    if (fresh.isNotEmpty) await _writeCache(merged);
    final inRange = merged
        .where(
          (event) =>
              !event.sortInstantUtc.isBefore(startUtc.toUtc()) &&
              event.sortInstantUtc.isBefore(endUtc.toUtc()),
        )
        .toList(growable: false);
    return EventQueryResult(
      events: inRange,
      isStale: fresh.isEmpty && cached.isNotEmpty,
      providerErrors: List.unmodifiable(errors),
    );
  }

  @override
  Future<AstronomicalEvent?> findById(String id) async {
    for (final event in await _readCache()) {
      if (event.id == id) return event;
    }
    final now = DateTime.now().toUtc();
    final result = await query(
      DateTime.utc(now.year - 1),
      DateTime.utc(now.year + 3),
    );
    for (final event in result.events) {
      if (event.id == id) return event;
    }
    return null;
  }

  static List<AstronomicalEvent> mergeEvents(
    Iterable<AstronomicalEvent> candidates,
  ) {
    final byId = <String, AstronomicalEvent>{};
    final semanticIds = <String, String>{};
    for (final event in candidates) {
      final existingId = semanticIds[event.semanticKey];
      final key = existingId ?? event.id;
      final existing = byId[key];
      if (existing == null ||
          !event.sourceUpdatedAt.isBefore(existing.sourceUpdatedAt)) {
        if (existingId != null && existingId != event.id) {
          byId.remove(existingId);
        }
        byId[event.id] = event;
        semanticIds[event.semanticKey] = event.id;
      }
    }
    final result = byId.values.toList()
      ..sort((a, b) => a.sortInstantUtc.compareTo(b.sortInstantUtc));
    return List.unmodifiable(result);
  }

  Future<List<AstronomicalEvent>> _readCache() async {
    final raw = await store.readString(_cacheKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map(
            (item) => AstronomicalEvent.fromJson(
              (item as Map).cast<String, Object?>(),
            ),
          )
          .toList(growable: false);
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<void> _writeCache(List<AstronomicalEvent> events) => store.writeString(
    _cacheKey,
    jsonEncode(events.map((event) => event.toJson()).toList()),
  );
}

class EventLocalizer {
  const EventLocalizer(this.engine);

  final AstronomyEngine engine;

  Future<AstronomicalEvent> assess(
    AstronomicalEvent event,
    ObserverLocation observer,
  ) async {
    if (event.type != AstronomicalEventType.lunarPhase) {
      return event.copyWith(
        presentationTimeZone: observer.ianaTimeZone,
        localAssessmentNote: 'Evento global; no requiere visibilidad local.',
      );
    }
    final details = event.details;
    if (details is LunarPhaseEventDetails &&
        details.phase == PrincipalLunarPhase.newMoon) {
      return event.copyWith(
        presentationTimeZone: observer.ianaTimeZone,
        localAssessmentNote: 'La Luna nueva no es una oportunidad de observación visual directa.',
      );
    }
    final position = await engine.position(
      body: SolarSystemBody.moon,
      atUtc: event.maximumUtc,
      observer: observer,
    );
    final visible = position.horizontal.elevationDegrees >= 0;
    return event.copyWith(
      presentationTimeZone: observer.ianaTimeZone,
      localVisibility: visible
          ? EventLocalVisibility.potentiallyVisible
          : EventLocalVisibility.notGeometricallyVisible,
      azimuthDegreesTrueNorth: position.horizontal.azimuthDegreesTrueNorth,
      elevationDegrees: position.horizontal.elevationDegrees,
      localAssessmentNote: visible
          ? 'Luna sobre el horizonte geométrico al instante de la fase; no garantiza cielo despejado.'
          : 'Luna bajo el horizonte geométrico local al instante exacto de la fase.',
    );
  }
}

class FavoriteEventStore {
  const FavoriteEventStore(this.store);

  static const _key = 'astravela.events.favorites.v1';
  final KeyValueStore store;

  Future<Set<String>> load() async {
    final raw = await store.readString(_key);
    if (raw == null) return <String>{};
    try {
      return (jsonDecode(raw) as List).cast<String>().toSet();
    } on FormatException {
      return <String>{};
    } on TypeError {
      return <String>{};
    }
  }

  Future<Set<String>> toggle(String eventId) async {
    final values = await load();
    values.contains(eventId) ? values.remove(eventId) : values.add(eventId);
    await store.writeString(_key, jsonEncode(values.toList()..sort()));
    return values;
  }
}
