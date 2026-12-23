import '../../../core/domain/data_provenance.dart';
import '../../location/domain/observer_location.dart';

enum SolarSystemBody {
  sun,
  moon,
  mercury,
  venus,
  mars,
  jupiter,
  saturn,
  uranus,
  neptune,
}

enum AtmosphericRefraction { none, standard }

enum HorizonEventState { normal, alwaysAbove, alwaysBelow }

class EquatorialCoordinates {
  const EquatorialCoordinates({
    required this.rightAscensionDegrees,
    required this.declinationDegrees,
    required this.frame,
    required this.epoch,
    required this.isTopocentric,
  });

  final double rightAscensionDegrees;
  final double declinationDegrees;
  final String frame;
  final String epoch;
  final bool isTopocentric;
}

class HorizontalCoordinates {
  const HorizontalCoordinates({
    required this.azimuthDegreesTrueNorth,
    required this.elevationDegrees,
    required this.refraction,
  });

  final double azimuthDegreesTrueNorth;
  final double elevationDegrees;
  final AtmosphericRefraction refraction;

  bool get isAboveGeometricHorizon => elevationDegrees >= 0;
}

class BodyPosition {
  const BodyPosition({
    required this.body,
    required this.atUtc,
    required this.equatorial,
    required this.horizontal,
    required this.distanceAstronomicalUnits,
    required this.provenance,
  });

  final SolarSystemBody body;
  final DateTime atUtc;
  final EquatorialCoordinates equatorial;
  final HorizontalCoordinates horizontal;
  final double distanceAstronomicalUnits;
  final DataProvenance provenance;

  bool get isAboveHorizon => horizontal.isAboveGeometricHorizon;
}

class RiseSetTransit {
  const RiseSetTransit({
    required this.state,
    required this.horizonAltitudeDegrees,
    this.riseUtc,
    this.transitUtc,
    this.setUtc,
    this.maximumElevationDegrees,
  });

  final DateTime? riseUtc;
  final DateTime? transitUtc;
  final DateTime? setUtc;
  final double? maximumElevationDegrees;
  final HorizonEventState state;
  final double horizonAltitudeDegrees;
}

class AstronomicalInterval {
  const AstronomicalInterval({required this.startUtc, required this.endUtc});

  final DateTime startUtc;
  final DateTime endUtc;

  Duration get duration => endUtc.difference(startUtc);
}

class TwilightTimes {
  const TwilightTimes({
    required this.localDayStartUtc,
    required this.localDayEndUtc,
    required this.sunriseState,
    required this.civilState,
    required this.nauticalState,
    required this.astronomicalState,
    required this.astronomicalDarkness,
    this.sunriseUtc,
    this.solarTransitUtc,
    this.sunsetUtc,
    this.maximumSolarElevationDegrees,
    this.civilDawnUtc,
    this.civilDuskUtc,
    this.nauticalDawnUtc,
    this.nauticalDuskUtc,
    this.astronomicalDawnUtc,
    this.astronomicalDuskUtc,
  });

  final DateTime localDayStartUtc;
  final DateTime localDayEndUtc;
  final DateTime? sunriseUtc;
  final DateTime? solarTransitUtc;
  final DateTime? sunsetUtc;
  final double? maximumSolarElevationDegrees;
  final DateTime? civilDawnUtc;
  final DateTime? civilDuskUtc;
  final DateTime? nauticalDawnUtc;
  final DateTime? nauticalDuskUtc;
  final DateTime? astronomicalDawnUtc;
  final DateTime? astronomicalDuskUtc;
  final HorizonEventState sunriseState;
  final HorizonEventState civilState;
  final HorizonEventState nauticalState;
  final HorizonEventState astronomicalState;
  final List<AstronomicalInterval> astronomicalDarkness;

  Duration get localDayDuration => localDayEndUtc.difference(localDayStartUtc);

  Duration? get daylightDuration => sunriseUtc == null || sunsetUtc == null
      ? null
      : sunsetUtc!.difference(sunriseUtc!);
}

class LunarIllumination {
  const LunarIllumination({
    required this.fraction,
    required this.phaseAngleDegrees,
    required this.phaseCycleDegrees,
    required this.isWaxing,
  });

  final double fraction;
  final double phaseAngleDegrees;
  final double phaseCycleDegrees;
  final bool isWaxing;
}

abstract interface class AstronomyEngine {
  String get engineVersion;

  Future<BodyPosition> position({
    required SolarSystemBody body,
    required DateTime atUtc,
    required ObserverLocation observer,
    AtmosphericRefraction refraction = AtmosphericRefraction.none,
  });

  Future<RiseSetTransit> riseSet({
    required SolarSystemBody body,
    required DateTime localDate,
    required ObserverLocation observer,
  });

  Future<TwilightTimes> twilight({
    required DateTime localDate,
    required ObserverLocation observer,
  });

  Future<LunarIllumination> lunarIllumination(DateTime atUtc);
}

class AstronomyCapabilityUnavailable implements Exception {
  const AstronomyCapabilityUnavailable(this.capability);

  final String capability;

  @override
  String toString() => 'Capacidad astronómica no validada: $capability';
}
