import '../../../core/domain/data_provenance.dart';

enum AstronomicalEventType {
  lunarPhase,
  season,
  planetaryOpportunity,
  conjunction,
  angularApproach,
  meteorShower,
  eclipse,
  smallBodyApproach,
  solarActivity,
  satellitePass,
}

enum EventTemporalPrecision { minute, hour, day, interval }

enum EventGeographicScope { global, regional, local }

enum EventLocalVisibility {
  global,
  potentiallyVisible,
  notGeometricallyVisible,
  unknown,
}

enum EventImportance { routine, notable, major }

enum AstronomicalEventStatus { scheduled, active, completed, cancelled }

enum EventUncertainty { low, medium, high, unknown }

sealed class AstronomicalEventDetails {
  const AstronomicalEventDetails();

  Map<String, Object?> toJson();
}

enum PrincipalLunarPhase { newMoon, firstQuarter, fullMoon, lastQuarter }

class LunarPhaseEventDetails extends AstronomicalEventDetails {
  const LunarPhaseEventDetails(this.phase);

  final PrincipalLunarPhase phase;

  @override
  Map<String, Object?> toJson() => {'kind': 'lunarPhase', 'phase': phase.name};
}

enum EarthSeason {
  marchEquinox,
  juneSolstice,
  septemberEquinox,
  decemberSolstice,
}

class SeasonEventDetails extends AstronomicalEventDetails {
  const SeasonEventDetails(this.season);

  final EarthSeason season;

  @override
  Map<String, Object?> toJson() => {'kind': 'season', 'season': season.name};
}

class MeteorShowerEventDetails extends AstronomicalEventDetails {
  const MeteorShowerEventDetails({
    required this.iauCode,
    required this.radiantRightAscensionDegrees,
    required this.radiantDeclinationDegrees,
    required this.referenceZhr,
    required this.zhrQualifier,
    required this.catalogEdition,
  });

  final String iauCode;
  final double radiantRightAscensionDegrees;
  final double radiantDeclinationDegrees;
  final int referenceZhr;
  final String? zhrQualifier;
  final String catalogEdition;

  @override
  Map<String, Object?> toJson() => {
    'kind': 'meteorShower',
    'iauCode': iauCode,
    'radiantRaDegrees': radiantRightAscensionDegrees,
    'radiantDecDegrees': radiantDeclinationDegrees,
    'referenceZhr': referenceZhr,
    'zhrQualifier': zhrQualifier,
    'catalogEdition': catalogEdition,
  };
}

enum EclipseKind { solar, lunar }

/// NASA catalogue reference. Local contacts are intentionally nullable: this
/// model never implies local visibility from a global eclipse maximum.
class EclipseEventDetails extends AstronomicalEventDetails {
  const EclipseEventDetails({
    required this.kind,
    required this.catalogYear,
    this.globalDuration,
    this.localCircumstancesAvailable = false,
  });

  final EclipseKind kind;
  final int catalogYear;
  final Duration? globalDuration;
  final bool localCircumstancesAvailable;

  @override
  Map<String, Object?> toJson() => {
    'kind': 'eclipse',
    'eclipseKind': kind.name,
    'catalogYear': catalogYear,
    'globalDurationSeconds': globalDuration?.inSeconds,
    'localCircumstancesAvailable': localCircumstancesAvailable,
  };
}

class PlanetaryEventDetails extends AstronomicalEventDetails {
  const PlanetaryEventDetails({
    required this.phenomenon,
    required this.firstBody,
    required this.secondBody,
    required this.separationDegrees,
    required this.signedLongitudeDifferenceDegrees,
    required this.calculationVersion,
  });

  final String phenomenon;
  final String firstBody;
  final String secondBody;
  final double separationDegrees;
  final double signedLongitudeDifferenceDegrees;
  final String calculationVersion;

  @override
  Map<String, Object?> toJson() => {
    'kind': 'planetary',
    'phenomenon': phenomenon,
    'firstBody': firstBody,
    'secondBody': secondBody,
    'separationDegrees': separationDegrees,
    'signedLongitudeDifferenceDegrees': signedLongitudeDifferenceDegrees,
    'calculationVersion': calculationVersion,
  };
}

class AstronomicalEvent {
  const AstronomicalEvent({
    required this.id,
    required this.type,
    required this.subtype,
    required this.title,
    required this.description,
    required this.celestialBodies,
    required this.maximumUtc,
    required this.presentationTimeZone,
    required this.temporalPrecision,
    required this.geographicScope,
    required this.localVisibility,
    required this.importance,
    required this.status,
    required this.provenance,
    required this.sourceUpdatedAt,
    required this.validUntil,
    required this.catalogVersion,
    required this.uncertainty,
    this.startUtc,
    this.endUtc,
    this.azimuthDegreesTrueNorth,
    this.elevationDegrees,
    this.details,
    this.localAssessmentNote,
  });

  final String id;
  final AstronomicalEventType type;
  final String subtype;
  final String title;
  final String description;
  final List<String> celestialBodies;
  final DateTime? startUtc;
  final DateTime maximumUtc;
  final DateTime? endUtc;
  final String presentationTimeZone;
  final EventTemporalPrecision temporalPrecision;
  final EventGeographicScope geographicScope;
  final EventLocalVisibility localVisibility;
  final double? azimuthDegreesTrueNorth;
  final double? elevationDegrees;
  final EventImportance importance;
  final AstronomicalEventStatus status;
  final DataProvenance provenance;
  final DateTime sourceUpdatedAt;
  final DateTime validUntil;
  final String catalogVersion;
  final EventUncertainty uncertainty;
  final AstronomicalEventDetails? details;
  final String? localAssessmentNote;

  DateTime get sortInstantUtc => startUtc ?? maximumUtc;
  bool get isDemo => provenance.kind == DataKind.demo;

  String get semanticKey =>
      '${type.name}|$subtype|${maximumUtc.toUtc().millisecondsSinceEpoch ~/ 60000}';

  AstronomicalEvent copyWith({
    EventLocalVisibility? localVisibility,
    double? azimuthDegreesTrueNorth,
    double? elevationDegrees,
    String? presentationTimeZone,
    String? localAssessmentNote,
    AstronomicalEventStatus? status,
  }) => AstronomicalEvent(
    id: id,
    type: type,
    subtype: subtype,
    title: title,
    description: description,
    celestialBodies: celestialBodies,
    startUtc: startUtc,
    maximumUtc: maximumUtc,
    endUtc: endUtc,
    presentationTimeZone: presentationTimeZone ?? this.presentationTimeZone,
    temporalPrecision: temporalPrecision,
    geographicScope: geographicScope,
    localVisibility: localVisibility ?? this.localVisibility,
    azimuthDegreesTrueNorth:
        azimuthDegreesTrueNorth ?? this.azimuthDegreesTrueNorth,
    elevationDegrees: elevationDegrees ?? this.elevationDegrees,
    importance: importance,
    status: status ?? this.status,
    provenance: provenance,
    sourceUpdatedAt: sourceUpdatedAt,
    validUntil: validUntil,
    catalogVersion: catalogVersion,
    uncertainty: uncertainty,
    details: details,
    localAssessmentNote: localAssessmentNote ?? this.localAssessmentNote,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'subtype': subtype,
    'title': title,
    'description': description,
    'celestialBodies': celestialBodies,
    'startUtc': startUtc?.toUtc().toIso8601String(),
    'maximumUtc': maximumUtc.toUtc().toIso8601String(),
    'endUtc': endUtc?.toUtc().toIso8601String(),
    'presentationTimeZone': presentationTimeZone,
    'temporalPrecision': temporalPrecision.name,
    'geographicScope': geographicScope.name,
    'localVisibility': localVisibility.name,
    'azimuthDegreesTrueNorth': azimuthDegreesTrueNorth,
    'elevationDegrees': elevationDegrees,
    'importance': importance.name,
    'status': status.name,
    'sourceName': provenance.sourceName,
    'sourceUrl': provenance.sourceUrl.toString(),
    'retrievedAt': provenance.retrievedAt.toUtc().toIso8601String(),
    'provenanceKind': provenance.kind.name,
    'provenanceQuality': provenance.quality.name,
    'provenanceValidUntil': provenance.validUntil?.toUtc().toIso8601String(),
    'methodVersion': provenance.methodVersion,
    'sourceUpdatedAt': sourceUpdatedAt.toUtc().toIso8601String(),
    'validUntil': validUntil.toUtc().toIso8601String(),
    'catalogVersion': catalogVersion,
    'uncertainty': uncertainty.name,
    'details': details?.toJson(),
    'localAssessmentNote': localAssessmentNote,
  };

  factory AstronomicalEvent.fromJson(Map<String, Object?> json) {
    final detailsJson = (json['details'] as Map?)?.cast<String, Object?>();
    AstronomicalEventDetails? details;
    if (detailsJson?['kind'] == 'lunarPhase') {
      details = LunarPhaseEventDetails(
        PrincipalLunarPhase.values.byName(detailsJson!['phase']! as String),
      );
    } else if (detailsJson?['kind'] == 'season') {
      details = SeasonEventDetails(
        EarthSeason.values.byName(detailsJson!['season']! as String),
      );
    } else if (detailsJson?['kind'] == 'meteorShower') {
      details = MeteorShowerEventDetails(
        iauCode: detailsJson!['iauCode']! as String,
        radiantRightAscensionDegrees: (detailsJson['radiantRaDegrees']! as num)
            .toDouble(),
        radiantDeclinationDegrees: (detailsJson['radiantDecDegrees']! as num)
            .toDouble(),
        referenceZhr: detailsJson['referenceZhr']! as int,
        zhrQualifier: detailsJson['zhrQualifier'] as String?,
        catalogEdition: detailsJson['catalogEdition']! as String,
      );
    } else if (detailsJson?['kind'] == 'eclipse') {
      details = EclipseEventDetails(
        kind: EclipseKind.values.byName(detailsJson!['eclipseKind']! as String),
        catalogYear: detailsJson['catalogYear']! as int,
        globalDuration: (detailsJson['globalDurationSeconds'] as num?) == null
            ? null
            : Duration(
                seconds: (detailsJson['globalDurationSeconds']! as num).toInt(),
              ),
        localCircumstancesAvailable:
            detailsJson['localCircumstancesAvailable'] as bool? ?? false,
      );
    } else if (detailsJson?['kind'] == 'planetary') {
      details = PlanetaryEventDetails(
        phenomenon: detailsJson!['phenomenon']! as String,
        firstBody: detailsJson['firstBody']! as String,
        secondBody: detailsJson['secondBody']! as String,
        separationDegrees: (detailsJson['separationDegrees']! as num)
            .toDouble(),
        signedLongitudeDifferenceDegrees:
            (detailsJson['signedLongitudeDifferenceDegrees']! as num)
                .toDouble(),
        calculationVersion: detailsJson['calculationVersion']! as String,
      );
    }
    return AstronomicalEvent(
      id: json['id']! as String,
      type: AstronomicalEventType.values.byName(json['type']! as String),
      subtype: json['subtype']! as String,
      title: json['title']! as String,
      description: json['description']! as String,
      celestialBodies: (json['celestialBodies']! as List).cast<String>(),
      startUtc: _date(json['startUtc']),
      maximumUtc: DateTime.parse(json['maximumUtc']! as String).toUtc(),
      endUtc: _date(json['endUtc']),
      presentationTimeZone: json['presentationTimeZone']! as String,
      temporalPrecision: EventTemporalPrecision.values.byName(
        json['temporalPrecision']! as String,
      ),
      geographicScope: EventGeographicScope.values.byName(
        json['geographicScope']! as String,
      ),
      localVisibility: EventLocalVisibility.values.byName(
        json['localVisibility']! as String,
      ),
      azimuthDegreesTrueNorth: (json['azimuthDegreesTrueNorth'] as num?)
          ?.toDouble(),
      elevationDegrees: (json['elevationDegrees'] as num?)?.toDouble(),
      importance: EventImportance.values.byName(json['importance']! as String),
      status: AstronomicalEventStatus.values.byName(json['status']! as String),
      provenance: DataProvenance(
        sourceName: json['sourceName']! as String,
        sourceUrl: Uri.parse(json['sourceUrl']! as String),
        retrievedAt: DateTime.parse(json['retrievedAt']! as String).toUtc(),
        kind: DataKind.values.byName(json['provenanceKind']! as String),
        quality: DataQuality.values.byName(
          json['provenanceQuality']! as String,
        ),
        validUntil: _date(json['provenanceValidUntil']),
        methodVersion: json['methodVersion'] as String?,
      ),
      sourceUpdatedAt: DateTime.parse(json['sourceUpdatedAt']! as String)
          .toUtc(),
      validUntil: DateTime.parse(json['validUntil']! as String).toUtc(),
      catalogVersion: json['catalogVersion']! as String,
      uncertainty: EventUncertainty.values.byName(
        json['uncertainty']! as String,
      ),
      details: details,
      localAssessmentNote: json['localAssessmentNote'] as String?,
    );
  }

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toUtc();
}
