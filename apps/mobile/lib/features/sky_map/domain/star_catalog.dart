import 'dart:convert';

class StarCatalogEntry {
  const StarCatalogEntry({
    required this.id,
    required this.hrNumber,
    required this.rightAscensionDegreesJ2000,
    required this.declinationDegreesJ2000,
    required this.epochJulianYear,
    required this.visualMagnitude,
    required this.source,
    this.commonName,
    this.designation,
    this.properMotionRaCosDecArcsecPerYear,
    this.properMotionDecArcsecPerYear,
    this.parallaxArcsec,
    this.spectralType,
    this.bvColorIndex,
  });

  final String id;
  final int hrNumber;
  final String? commonName;
  final String? designation;
  final double rightAscensionDegreesJ2000;
  final double declinationDegreesJ2000;
  final double epochJulianYear;
  final double visualMagnitude;
  final double? properMotionRaCosDecArcsecPerYear;
  final double? properMotionDecArcsecPerYear;
  final double? parallaxArcsec;
  final String? spectralType;
  final double? bvColorIndex;
  final String source;

  double? get distanceParsecs => parallaxArcsec != null && parallaxArcsec! > 0
      ? 1 / parallaxArcsec!
      : null;

  String get displayName => commonName ?? designation ?? id;

  factory StarCatalogEntry.fromJson(Map<String, Object?> json, String source) {
    double? optionalNumber(String key) => (json[key] as num?)?.toDouble();
    return StarCatalogEntry(
      id: json['id']! as String,
      hrNumber: json['hr']! as int,
      commonName: json['commonName'] as String?,
      designation: json['designation'] as String?,
      rightAscensionDegreesJ2000: (json['raDegJ2000']! as num).toDouble(),
      declinationDegreesJ2000: (json['decDegJ2000']! as num).toDouble(),
      epochJulianYear: (json['epochJulianYear']! as num).toDouble(),
      visualMagnitude: (json['visualMagnitude']! as num).toDouble(),
      properMotionRaCosDecArcsecPerYear: optionalNumber('pmRaCosDecArcsecYr'),
      properMotionDecArcsecPerYear: optionalNumber('pmDecArcsecYr'),
      parallaxArcsec: optionalNumber('parallaxArcsec'),
      spectralType: json['spectralType'] as String?,
      bvColorIndex: optionalNumber('bvColorIndex'),
      source: source,
    );
  }
}

class StarCatalog {
  const StarCatalog({
    required this.version,
    required this.catalogName,
    required this.attribution,
    required this.entries,
  });

  final int version;
  final String catalogName;
  final String attribution;
  final List<StarCatalogEntry> entries;

  factory StarCatalog.decode(String source) {
    final root = jsonDecode(source) as Map<String, Object?>;
    final sourceName = root['catalogCode']! as String;
    final raw = root['stars']! as List<Object?>;
    final entries = raw
        .map(
          (value) => StarCatalogEntry.fromJson(
            value! as Map<String, Object?>,
            sourceName,
          ),
        )
        .toList(growable: false);
    final expected = root['objectCount']! as int;
    if (entries.length != expected ||
        entries.map((e) => e.id).toSet().length != expected) {
      throw const FormatException(
        'Star catalog count or stable IDs are invalid.',
      );
    }
    return StarCatalog(
      version: root['schemaVersion']! as int,
      catalogName: root['catalog']! as String,
      attribution: root['attribution']! as String,
      entries: entries,
    );
  }

  List<StarCatalogEntry> search(String query, {int limit = 30}) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return entries.take(limit).toList(growable: false);
    return entries
        .where((entry) {
          return entry.id.toLowerCase().contains(normalized) ||
              (entry.commonName?.toLowerCase().contains(normalized) ?? false) ||
              (entry.designation?.toLowerCase().contains(normalized) ?? false);
        })
        .take(limit)
        .toList(growable: false);
  }
}
