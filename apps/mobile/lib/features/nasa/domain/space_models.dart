enum SpaceFreshness { live, cached, stale }

enum SpaceFailureKind {
  network,
  timeout,
  rateLimited,
  invalidPayload,
  unsupportedSchema,
  staleElements,
  unavailable,
}

class SpaceDataException implements Exception {
  const SpaceDataException(this.kind, this.message);

  final SpaceFailureKind kind;
  final String message;

  @override
  String toString() => message;
}

class SpaceLoadResult<T> {
  const SpaceLoadResult({
    required this.value,
    required this.freshness,
    this.refreshError,
  });

  final T value;
  final SpaceFreshness freshness;
  final String? refreshError;
}

enum ApodMediaType { image, video, iframe, other }

class ApodEntry {
  const ApodEntry({
    required this.id,
    required this.date,
    required this.title,
    required this.permalink,
    required this.mediaType,
    required this.explanation,
    this.credit,
    this.copyright,
    this.altText,
    this.mediaUrl,
    this.hdUrl,
  });

  final int id;
  final DateTime date;
  final String title;
  final Uri permalink;
  final ApodMediaType mediaType;
  final String explanation;
  final String? credit;
  final String? copyright;
  final String? altText;
  final Uri? mediaUrl;
  final Uri? hdUrl;

  String get stableId => date.toIso8601String().substring(0, 10);

  Map<String, Object?> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'title': title,
    'permalink': permalink.toString(),
    'mediaType': mediaType.name,
    'explanation': explanation,
    'credit': credit,
    'copyright': copyright,
    'altText': altText,
    'mediaUrl': mediaUrl?.toString(),
    'hdUrl': hdUrl?.toString(),
  };

  factory ApodEntry.fromJson(Map<String, Object?> json) => ApodEntry(
    id: json['id']! as int,
    date: DateTime.parse(json['date']! as String).toUtc(),
    title: json['title']! as String,
    permalink: Uri.parse(json['permalink']! as String),
    mediaType: ApodMediaType.values.byName(json['mediaType']! as String),
    explanation: json['explanation']! as String,
    credit: json['credit'] as String?,
    copyright: json['copyright'] as String?,
    altText: json['altText'] as String?,
    mediaUrl: _nullableUri(json['mediaUrl']),
    hdUrl: _nullableUri(json['hdUrl']),
  );
}

class ApodPage {
  const ApodPage({
    required this.page,
    required this.totalPages,
    required this.fetchedAtUtc,
    required this.validUntilUtc,
    required this.items,
  });

  final int page;
  final int totalPages;
  final DateTime fetchedAtUtc;
  final DateTime validUntilUtc;
  final List<ApodEntry> items;

  Map<String, Object?> toJson() => {
    'page': page,
    'totalPages': totalPages,
    'fetchedAtUtc': fetchedAtUtc.toIso8601String(),
    'validUntilUtc': validUntilUtc.toIso8601String(),
    'items': items.map((entry) => entry.toJson()).toList(),
  };

  factory ApodPage.fromJson(Map<String, Object?> json) => ApodPage(
    page: json['page']! as int,
    totalPages: json['totalPages']! as int,
    fetchedAtUtc: DateTime.parse(json['fetchedAtUtc']! as String).toUtc(),
    validUntilUtc: DateTime.parse(json['validUntilUtc']! as String).toUtc(),
    items: (json['items']! as List<Object?>)
        .map((item) => ApodEntry.fromJson(item! as Map<String, Object?>))
        .toList(growable: false),
  );
}

class IssElements {
  const IssElements({
    required this.objectName,
    required this.objectId,
    required this.noradCatalogId,
    required this.epochUtc,
    required this.meanMotionRevPerDay,
    required this.eccentricity,
    required this.inclinationDegrees,
    required this.raanDegrees,
    required this.argumentOfPericenterDegrees,
    required this.meanAnomalyDegrees,
    required this.bStar,
    required this.meanMotionDotRevPerDay2,
    required this.meanMotionDdotRevPerDay3,
    required this.fetchedAtUtc,
    required this.validUntilUtc,
  });

  final String objectName;
  final String objectId;
  final int noradCatalogId;
  final DateTime epochUtc;
  final double meanMotionRevPerDay;
  final double eccentricity;
  final double inclinationDegrees;
  final double raanDegrees;
  final double argumentOfPericenterDegrees;
  final double meanAnomalyDegrees;
  final double bStar;
  final double meanMotionDotRevPerDay2;
  final double meanMotionDdotRevPerDay3;
  final DateTime fetchedAtUtc;
  final DateTime validUntilUtc;

  Duration ageAt(DateTime utc) => utc.toUtc().difference(epochUtc);

  Map<String, Object?> toJson() => {
    'objectName': objectName,
    'objectId': objectId,
    'noradCatalogId': noradCatalogId,
    'epochUtc': epochUtc.toIso8601String(),
    'meanMotionRevPerDay': meanMotionRevPerDay,
    'eccentricity': eccentricity,
    'inclinationDegrees': inclinationDegrees,
    'raanDegrees': raanDegrees,
    'argumentOfPericenterDegrees': argumentOfPericenterDegrees,
    'meanAnomalyDegrees': meanAnomalyDegrees,
    'bStar': bStar,
    'meanMotionDotRevPerDay2': meanMotionDotRevPerDay2,
    'meanMotionDdotRevPerDay3': meanMotionDdotRevPerDay3,
    'fetchedAtUtc': fetchedAtUtc.toIso8601String(),
    'validUntilUtc': validUntilUtc.toIso8601String(),
  };

  factory IssElements.fromJson(Map<String, Object?> json) => IssElements(
    objectName: json['objectName']! as String,
    objectId: json['objectId']! as String,
    noradCatalogId: json['noradCatalogId']! as int,
    epochUtc: DateTime.parse(json['epochUtc']! as String).toUtc(),
    meanMotionRevPerDay: (json['meanMotionRevPerDay']! as num).toDouble(),
    eccentricity: (json['eccentricity']! as num).toDouble(),
    inclinationDegrees: (json['inclinationDegrees']! as num).toDouble(),
    raanDegrees: (json['raanDegrees']! as num).toDouble(),
    argumentOfPericenterDegrees: (json['argumentOfPericenterDegrees']! as num)
        .toDouble(),
    meanAnomalyDegrees: (json['meanAnomalyDegrees']! as num).toDouble(),
    bStar: (json['bStar']! as num).toDouble(),
    meanMotionDotRevPerDay2: (json['meanMotionDotRevPerDay2']! as num)
        .toDouble(),
    meanMotionDdotRevPerDay3: (json['meanMotionDdotRevPerDay3']! as num)
        .toDouble(),
    fetchedAtUtc: DateTime.parse(json['fetchedAtUtc']! as String).toUtc(),
    validUntilUtc: DateTime.parse(json['validUntilUtc']! as String).toUtc(),
  );
}

class IssTrackPoint {
  const IssTrackPoint({
    required this.atUtc,
    required this.latitudeDegrees,
    required this.longitudeDegrees,
    required this.altitudeKilometers,
  });

  final DateTime atUtc;
  final double latitudeDegrees;
  final double longitudeDegrees;
  final double altitudeKilometers;
}

class IssPassPrediction {
  const IssPassPrediction({
    required this.riseUtc,
    required this.culminationUtc,
    required this.setUtc,
    required this.riseAzimuthDegrees,
    required this.maximumElevationDegrees,
    required this.duration,
    required this.potentiallyVisible,
  });

  final DateTime riseUtc;
  final DateTime culminationUtc;
  final DateTime setUtc;
  final double riseAzimuthDegrees;
  final double maximumElevationDegrees;
  final Duration duration;
  final bool potentiallyVisible;
}

class IssVector {
  const IssVector(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;
}

class IssSnapshot {
  const IssSnapshot({
    required this.elements,
    required this.calculatedAtUtc,
    required this.position,
    required this.speedKilometersPerHour,
    required this.temePositionKilometers,
    required this.temeVelocityKilometersPerSecond,
    required this.track,
    required this.passes,
    required this.observerLabel,
    required this.observerTimeZone,
  });

  final IssElements elements;
  final DateTime calculatedAtUtc;
  final IssTrackPoint position;
  final double speedKilometersPerHour;
  final IssVector temePositionKilometers;
  final IssVector temeVelocityKilometersPerSecond;
  final List<IssTrackPoint> track;
  final List<IssPassPrediction> passes;
  final String? observerLabel;
  final String? observerTimeZone;
}

class NeoApproach {
  const NeoApproach({
    required this.designation,
    required this.orbitId,
    required this.julianDateTdb,
    required this.closeApproachTdb,
    required this.distanceAu,
    required this.minimumDistanceAu,
    required this.maximumDistanceAu,
    required this.relativeVelocityKilometersPerSecond,
    required this.timeUncertainty3Sigma,
    this.absoluteMagnitude,
    this.diameterKilometers,
    this.diameterSigmaKilometers,
    this.fullName,
  });

  static const astronomicalUnitKilometers = 149597870.7;
  static const lunarDistanceKilometers = 384400.0;

  final String designation;
  final String orbitId;
  final double julianDateTdb;
  final String closeApproachTdb;
  final double distanceAu;
  final double minimumDistanceAu;
  final double maximumDistanceAu;
  final double relativeVelocityKilometersPerSecond;
  final String timeUncertainty3Sigma;
  final double? absoluteMagnitude;
  final double? diameterKilometers;
  final double? diameterSigmaKilometers;
  final String? fullName;

  double get distanceKilometers => distanceAu * astronomicalUnitKilometers;
  double get lunarDistances => distanceKilometers / lunarDistanceKilometers;

  Map<String, Object?> toJson() => {
    'designation': designation,
    'orbitId': orbitId,
    'julianDateTdb': julianDateTdb,
    'closeApproachTdb': closeApproachTdb,
    'distanceAu': distanceAu,
    'minimumDistanceAu': minimumDistanceAu,
    'maximumDistanceAu': maximumDistanceAu,
    'relativeVelocityKilometersPerSecond': relativeVelocityKilometersPerSecond,
    'timeUncertainty3Sigma': timeUncertainty3Sigma,
    'absoluteMagnitude': absoluteMagnitude,
    'diameterKilometers': diameterKilometers,
    'diameterSigmaKilometers': diameterSigmaKilometers,
    'fullName': fullName,
  };

  factory NeoApproach.fromJson(Map<String, Object?> json) => NeoApproach(
    designation: json['designation']! as String,
    orbitId: json['orbitId']! as String,
    julianDateTdb: (json['julianDateTdb']! as num).toDouble(),
    closeApproachTdb: json['closeApproachTdb']! as String,
    distanceAu: (json['distanceAu']! as num).toDouble(),
    minimumDistanceAu: (json['minimumDistanceAu']! as num).toDouble(),
    maximumDistanceAu: (json['maximumDistanceAu']! as num).toDouble(),
    relativeVelocityKilometersPerSecond:
        (json['relativeVelocityKilometersPerSecond']! as num).toDouble(),
    timeUncertainty3Sigma: json['timeUncertainty3Sigma']! as String,
    absoluteMagnitude: (json['absoluteMagnitude'] as num?)?.toDouble(),
    diameterKilometers: (json['diameterKilometers'] as num?)?.toDouble(),
    diameterSigmaKilometers: (json['diameterSigmaKilometers'] as num?)
        ?.toDouble(),
    fullName: json['fullName'] as String?,
  );
}

class NeoCatalog {
  const NeoCatalog({
    required this.apiVersion,
    required this.source,
    required this.fetchedAtUtc,
    required this.validUntilUtc,
    required this.approaches,
  });

  final String apiVersion;
  final String source;
  final DateTime fetchedAtUtc;
  final DateTime validUntilUtc;
  final List<NeoApproach> approaches;

  Map<String, Object?> toJson() => {
    'apiVersion': apiVersion,
    'source': source,
    'fetchedAtUtc': fetchedAtUtc.toIso8601String(),
    'validUntilUtc': validUntilUtc.toIso8601String(),
    'approaches': approaches.map((item) => item.toJson()).toList(),
  };

  factory NeoCatalog.fromJson(Map<String, Object?> json) => NeoCatalog(
    apiVersion: json['apiVersion']! as String,
    source: json['source']! as String,
    fetchedAtUtc: DateTime.parse(json['fetchedAtUtc']! as String).toUtc(),
    validUntilUtc: DateTime.parse(json['validUntilUtc']! as String).toUtc(),
    approaches: (json['approaches']! as List<Object?>)
        .map((item) => NeoApproach.fromJson(item! as Map<String, Object?>))
        .toList(growable: false),
  );
}

Uri? _nullableUri(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return Uri.tryParse(raw);
}
