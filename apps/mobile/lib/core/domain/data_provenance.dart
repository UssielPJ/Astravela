enum DataKind { observed, forecast, calculated, editorial, demo }

enum DataQuality { verified, estimated, unknown }

class DataProvenance {
  const DataProvenance({
    required this.sourceName,
    required this.sourceUrl,
    required this.retrievedAt,
    required this.kind,
    required this.quality,
    this.validUntil,
    this.methodVersion,
  });

  final String sourceName;
  final Uri sourceUrl;
  final DateTime retrievedAt;
  final DateTime? validUntil;
  final DataKind kind;
  final DataQuality quality;
  final String? methodVersion;
}
