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

class ObserverLocation {
  const ObserverLocation({
    required this.id,
    required this.label,
    required this.latitudeDegrees,
    required this.longitudeDegrees,
    required this.ianaTimeZone,
    this.accuracyMeters,
  });
  final String id;
  final String label;
  final double latitudeDegrees;
  final double longitudeDegrees;
  final String ianaTimeZone;
  final double? accuracyMeters;
}

class AstronomicalEvent {
  const AstronomicalEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.startUtc,
    required this.endUtc,
    required this.bestWindowLabel,
    required this.visibilityLabel,
    required this.provenance,
  });
  final String id;
  final String title;
  final String category;
  final String summary;
  final DateTime startUtc;
  final DateTime endUtc;
  final String bestWindowLabel;
  final String visibilityLabel;
  final DataProvenance provenance;
}

class ObservationHour {
  const ObservationHour({
    required this.localTimeLabel,
    required this.score,
    required this.cloudPercent,
    required this.moonIlluminationPercent,
    required this.darknessPercent,
    required this.summary,
  });
  final String localTimeLabel;
  final int score;
  final int cloudPercent;
  final int moonIlluminationPercent;
  final int darknessPercent;
  final String summary;
}

class CelestialObject {
  const CelestialObject({
    required this.id,
    required this.name,
    required this.objectClass,
    required this.windowLabel,
    required this.altitudeDegrees,
    required this.directionLabel,
  });
  final String id;
  final String name;
  final String objectClass;
  final String windowLabel;
  final double altitudeDegrees;
  final String directionLabel;
}

class Ephemeris {
  const Ephemeris({
    required this.objectId,
    required this.atUtc,
    required this.azimuthDegreesTrueNorth,
    required this.elevationDegrees,
    required this.provenance,
  });
  final String objectId;
  final DateTime atUtc;
  final double azimuthDegreesTrueNorth;
  final double elevationDegrees;
  final DataProvenance provenance;
}

class ObservationWindow {
  const ObservationWindow({
    required this.startUtc,
    required this.endUtc,
    required this.confidenceLabel,
  });
  final DateTime startUtc;
  final DateTime endUtc;
  final String confidenceLabel;
}

class WeatherForecast {
  const WeatherForecast({required this.hours, required this.provenance});
  final List<ObservationHour> hours;
  final DataProvenance provenance;
}

class VisibilityAssessment {
  const VisibilityAssessment({
    required this.score,
    required this.label,
    required this.methodVersion,
    required this.isDemo,
  });
  final int? score;
  final String label;
  final String methodVersion;
  final bool isDemo;
}

class AlertPreference {
  const AlertPreference({required this.category, required this.enabled});
  final String category;
  final bool enabled;
}

class NotificationJob {
  const NotificationJob({
    required this.id,
    required this.eventId,
    required this.scheduledUtc,
  });
  final String id;
  final String eventId;
  final DateTime scheduledUtc;
}

class HomeSnapshot {
  const HomeSnapshot({
    required this.location,
    required this.event,
    required this.hours,
    required this.objects,
  });
  final ObserverLocation location;
  final AstronomicalEvent event;
  final List<ObservationHour> hours;
  final List<CelestialObject> objects;
}
