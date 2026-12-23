import '../../../core/domain/data_provenance.dart';
import '../../location/domain/observer_location.dart';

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
    this.atUtc,
    this.temperatureCelsius,
    this.relativeHumidityPercent,
    this.cloudCoverLowPercent,
    this.cloudCoverMidPercent,
    this.cloudCoverHighPercent,
    this.windSpeedKph,
    this.windDirectionDegrees,
    this.precipitationMillimeters,
    this.visibilityMeters,
    this.dewPointCelsius,
    this.sunAzimuthDegrees,
    this.sunElevationDegrees,
    this.moonAzimuthDegrees,
    this.moonElevationDegrees,
    this.isAstronomicallyDark,
    this.planetPositions = const [],
  });
  final String localTimeLabel;
  final int score;
  final int cloudPercent;
  final int moonIlluminationPercent;
  final int darknessPercent;
  final String summary;
  final DateTime? atUtc;
  final double? temperatureCelsius;
  final double? relativeHumidityPercent;
  final double? cloudCoverLowPercent;
  final double? cloudCoverMidPercent;
  final double? cloudCoverHighPercent;
  final double? windSpeedKph;
  final double? windDirectionDegrees;
  final double? precipitationMillimeters;
  final double? visibilityMeters;
  final double? dewPointCelsius;
  final double? sunAzimuthDegrees;
  final double? sunElevationDegrees;
  final double? moonAzimuthDegrees;
  final double? moonElevationDegrees;
  final bool? isAstronomicallyDark;
  final List<CalculatedPlanetPosition> planetPositions;
}

class CalculatedPlanetPosition {
  const CalculatedPlanetPosition({
    required this.name,
    required this.azimuthDegrees,
    required this.elevationDegrees,
    required this.distanceAstronomicalUnits,
  });

  final String name;
  final double azimuthDegrees;
  final double elevationDegrees;
  final double distanceAstronomicalUnits;

  bool get isAboveHorizon => elevationDegrees >= 0;
}

class DailyAstronomySummary {
  const DailyAstronomySummary({
    required this.methodVersion,
    required this.localDayStartUtc,
    required this.localDayEndUtc,
    required this.sunriseState,
    required this.astronomicalTwilightState,
    this.sunriseUtc,
    this.sunsetUtc,
    this.astronomicalDawnUtc,
    this.astronomicalDuskUtc,
  });

  final String methodVersion;
  final DateTime localDayStartUtc;
  final DateTime localDayEndUtc;
  final DateTime? sunriseUtc;
  final DateTime? sunsetUtc;
  final DateTime? astronomicalDawnUtc;
  final DateTime? astronomicalDuskUtc;
  final String sunriseState;
  final String astronomicalTwilightState;
}

class ObservationWindowSummary {
  const ObservationWindowSummary({
    required this.bodyName,
    required this.weatherCoverageFraction,
    required this.forecastStartUtc,
    required this.forecastEndUtc,
    this.geometricStartUtc,
    this.geometricEndUtc,
    this.weatherEstimatedStartUtc,
    this.weatherEstimatedEndUtc,
  });

  final String bodyName;
  final DateTime forecastStartUtc;
  final DateTime forecastEndUtc;
  final DateTime? geometricStartUtc;
  final DateTime? geometricEndUtc;
  final DateTime? weatherEstimatedStartUtc;
  final DateTime? weatherEstimatedEndUtc;
  final double weatherCoverageFraction;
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
    this.weatherProvenance,
    this.weatherIsCached = false,
    this.weatherIsStale = false,
    this.weatherMessage,
    this.hasSelectedLocation = false,
    this.dailyAstronomy,
    this.observationWindows = const [],
  });
  final ObserverLocation location;
  final AstronomicalEvent event;
  final List<ObservationHour> hours;
  final List<CelestialObject> objects;
  final DataProvenance? weatherProvenance;
  final bool weatherIsCached;
  final bool weatherIsStale;
  final String? weatherMessage;
  final bool hasSelectedLocation;
  final DailyAstronomySummary? dailyAstronomy;
  final List<ObservationWindowSummary> observationWindows;
}
