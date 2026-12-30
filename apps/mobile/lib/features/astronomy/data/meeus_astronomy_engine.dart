import 'dart:math' as math;

import 'package:astronomia/base.dart' as astro_base;
import 'package:astronomia/coord.dart' as astro_coord;
import 'package:astronomia/elliptic.dart' as astro_elliptic;
import 'package:astronomia/globe.dart' as astro_globe;
import 'package:astronomia/julian.dart' as astro_julian;
import 'package:astronomia/moonillum.dart' as astro_moon_illum;
import 'package:astronomia/moonposition.dart' as astro_moon;
import 'package:astronomia/nutation.dart' as astro_nutation;
import 'package:astronomia/parallax.dart' as astro_parallax;
import 'package:astronomia/planetposition.dart' as astro_planet;
import 'package:astronomia/refraction.dart' as astro_refraction;
import 'package:astronomia/sidereal.dart' as astro_sidereal;
import 'package:astronomia/solar.dart' as astro_solar;
import 'package:timezone/timezone.dart' as timezone;

import '../../../core/domain/data_provenance.dart';
import '../../../core/time/local_time_service.dart';
import '../../location/domain/observer_location.dart';
import '../domain/astronomy_engine.dart';
import '../domain/geocentric_ephemeris.dart';

class MeeusAstronomyEngine implements AstronomyEngine, GeocentricEphemeris {
  MeeusAstronomyEngine()
    : _earth = astro_planet.Planet(astro_planet.planetEarth),
      _planets = {
        SolarSystemBody.mercury: astro_planet.Planet(
          astro_planet.planetMercury,
        ),
        SolarSystemBody.venus: astro_planet.Planet(astro_planet.planetVenus),
        SolarSystemBody.mars: astro_planet.Planet(astro_planet.planetMars),
        SolarSystemBody.jupiter: astro_planet.Planet(
          astro_planet.planetJupiter,
        ),
        SolarSystemBody.saturn: astro_planet.Planet(astro_planet.planetSaturn),
        SolarSystemBody.uranus: astro_planet.Planet(astro_planet.planetUranus),
        SolarSystemBody.neptune: astro_planet.Planet(
          astro_planet.planetNeptune,
        ),
      } {
    LocalTimeService.ensureInitialized();
  }

  static const _sampleStep = Duration(minutes: 5);
  static const _astronomicalUnitKilometers = 149597870.7;

  final astro_planet.Planet _earth;
  final Map<SolarSystemBody, astro_planet.Planet> _planets;

  @override
  String get engineVersion => 'meeus-vsop87b-local-2';

  @override
  GeocentricDirection geocentricDirection(
    SolarSystemBody body,
    DateTime atUtc,
  ) {
    final utc = atUtc.toUtc();
    final jde = _julianDay(utc) + _approximateDeltaTSeconds(utc) / 86400;
    final eq = _geocentricEquatorial(body, jde);
    final eps =
        astro_nutation.meanObliquity(jde) + astro_nutation.nutation(jde).dEps;
    // Inverse rotation of true equator-of-date to ecliptic-of-date.
    final x = math.cos(eq.dec) * math.cos(eq.ra);
    final y = math.cos(eq.dec) * math.sin(eq.ra);
    final z = math.sin(eq.dec);
    final eclipticY = y * math.cos(eps) + z * math.sin(eps);
    final eclipticZ = z * math.cos(eps) - y * math.sin(eps);
    return GeocentricDirection(
      equatorial: EquatorialCoordinates(
        rightAscensionDegrees: _normalizeDegrees(astro_base.toDeg(eq.ra)),
        declinationDegrees: astro_base.toDeg(eq.dec),
        frame: 'geocentric apparent equator and equinox of date, airless',
        epoch: 'date',
        isTopocentric: false,
      ),
      eclipticLongitudeDegrees: _normalizeDegrees(
        astro_base.toDeg(math.atan2(eclipticY, x)),
      ),
      eclipticLatitudeDegrees: astro_base.toDeg(
        math.asin(eclipticZ.clamp(-1.0, 1.0)),
      ),
    );
  }

  @override
  Future<BodyPosition> position({
    required SolarSystemBody body,
    required DateTime atUtc,
    required ObserverLocation observer,
    AtmosphericRefraction refraction = AtmosphericRefraction.none,
  }) async => _positionSync(
    body: body,
    atUtc: atUtc,
    observer: observer,
    refraction: refraction,
  );

  BodyPosition _positionSync({
    required SolarSystemBody body,
    required DateTime atUtc,
    required ObserverLocation observer,
    AtmosphericRefraction refraction = AtmosphericRefraction.none,
  }) {
    final utc = atUtc.toUtc();
    final jdUt = _julianDay(utc);
    final jde = jdUt + _approximateDeltaTSeconds(utc) / 86400;
    final geocentric = _geocentricEquatorial(body, jde);
    final latitude = astro_base.toRad(observer.latitudeDegrees);
    final longitude = astro_base.toRad(observer.longitudeDegrees);
    final sidereal = astro_sidereal.apparent(jdUt) / 86400 * 2 * math.pi;
    final geocentricHourAngle = _normalizeRadians(
      sidereal + longitude - geocentric.ra,
    );
    final constants = astro_globe.parallaxConstants(
      latitude,
      observer.elevationMeters ?? 0,
    );
    final topocentricDistance = _topocentricDistance(
      geocentric: geocentric,
      sidereal: sidereal,
      longitude: longitude,
      rhoSinPhiPrime: constants.rhsSinPhiPrime,
      rhoCosPhiPrime: constants.rhoCosPrime,
    );
    final equatorial = astro_parallax.topocentric(
      geocentric.ra,
      geocentric.dec,
      geocentric.distanceAu,
      constants.rhsSinPhiPrime,
      constants.rhoCosPrime,
      geocentricHourAngle,
      math.sin(astro_parallax.horizontal(geocentric.distanceAu)),
    );
    final hourAngle = _normalizeRadians(sidereal + longitude - equatorial.ra);
    final geometric = _toHorizontal(
      hourAngle: hourAngle,
      declination: equatorial.dec,
      latitude: latitude,
    );
    var elevation = geometric.elevation;
    if (refraction == AtmosphericRefraction.standard && elevation > -1) {
      elevation += astro_base.toDeg(
        astro_refraction.saemundsson(astro_base.toRad(elevation)),
      );
    }
    return BodyPosition(
      body: body,
      atUtc: utc,
      equatorial: EquatorialCoordinates(
        rightAscensionDegrees: _normalizeDegrees(
          astro_base.toDeg(equatorial.ra),
        ),
        declinationDegrees: astro_base.toDeg(equatorial.dec),
        frame: 'apparent equator and equinox of date, airless',
        epoch: 'date',
        isTopocentric: true,
      ),
      horizontal: HorizontalCoordinates(
        azimuthDegreesTrueNorth: geometric.azimuth,
        elevationDegrees: elevation,
        refraction: refraction,
      ),
      distanceAstronomicalUnits: topocentricDistance,
      provenance: DataProvenance(
        sourceName: 'Astronomia / Meeus / VSOP87B',
        sourceUrl: Uri.parse('https://pub.dev/packages/astronomia'),
        retrievedAt: utc,
        kind: DataKind.calculated,
        quality: DataQuality.estimated,
        methodVersion: engineVersion,
      ),
    );
  }

  double _topocentricDistance({
    required ({double ra, double dec, double distanceAu}) geocentric,
    required double sidereal,
    required double longitude,
    required double rhoSinPhiPrime,
    required double rhoCosPhiPrime,
  }) {
    const earthEquatorialRadiusAu = 6378.137 / _astronomicalUnitKilometers;
    final bodyX =
        geocentric.distanceAu *
        math.cos(geocentric.dec) *
        math.cos(geocentric.ra);
    final bodyY =
        geocentric.distanceAu *
        math.cos(geocentric.dec) *
        math.sin(geocentric.ra);
    final bodyZ = geocentric.distanceAu * math.sin(geocentric.dec);
    final localSidereal = sidereal + longitude;
    final observerX =
        earthEquatorialRadiusAu * rhoCosPhiPrime * math.cos(localSidereal);
    final observerY =
        earthEquatorialRadiusAu * rhoCosPhiPrime * math.sin(localSidereal);
    final observerZ = earthEquatorialRadiusAu * rhoSinPhiPrime;
    final x = bodyX - observerX;
    final y = bodyY - observerY;
    final z = bodyZ - observerZ;
    return math.sqrt(x * x + y * y + z * z);
  }

  ({double ra, double dec, double distanceAu}) _geocentricEquatorial(
    SolarSystemBody body,
    double jde,
  ) {
    if (body == SolarSystemBody.sun) {
      final equatorial = astro_solar.apparentEquatorial(jde);
      return (
        ra: equatorial.ra,
        dec: equatorial.dec,
        distanceAu: astro_solar.radius(astro_julian.j2000Century(jde)),
      );
    }
    if (body == SolarSystemBody.moon) {
      final equatorial = _moonEquatorial(jde);
      final moon = astro_moon.position(jde);
      return (
        ra: equatorial.ra,
        dec: equatorial.dec,
        distanceAu: moon.delta / _astronomicalUnitKilometers,
      );
    }
    final planet = _planets[body];
    if (planet == null) throw AstronomyCapabilityUnavailable(body.name);
    final equatorial = astro_elliptic.position(planet, _earth, jde);
    return (
      ra: equatorial.ra,
      dec: equatorial.dec,
      distanceAu: _planetDistance(planet, jde),
    );
  }

  double _planetDistance(astro_planet.Planet planet, double jde) {
    final earth = _earth.position(jde);
    var lightTimeDays = 0.0;
    var distance = 1.0;
    for (var iteration = 0; iteration < 2; iteration++) {
      final target = planet.position(jde - lightTimeDays);
      final x =
          target.range * math.cos(target.lat) * math.cos(target.lon) -
          earth.range * math.cos(earth.lat) * math.cos(earth.lon);
      final y =
          target.range * math.cos(target.lat) * math.sin(target.lon) -
          earth.range * math.cos(earth.lat) * math.sin(earth.lon);
      final z =
          target.range * math.sin(target.lat) -
          earth.range * math.sin(earth.lat);
      distance = math.sqrt(x * x + y * y + z * z);
      lightTimeDays = distance * 0.0057755183;
    }
    return distance;
  }

  ({double ra, double dec}) _moonEquatorial(double jde) {
    final moon = astro_moon.position(jde);
    final nutation = astro_nutation.nutation(jde);
    final obliquity = astro_nutation.meanObliquity(jde) + nutation.dEps;
    return astro_coord.eclToEq(
      moon.lon + nutation.dPsi,
      moon.lat,
      math.sin(obliquity),
      math.cos(obliquity),
    );
  }

  ({double azimuth, double elevation}) _toHorizontal({
    required double hourAngle,
    required double declination,
    required double latitude,
  }) {
    final elevation = math.asin(
      math.sin(latitude) * math.sin(declination) +
          math.cos(latitude) * math.cos(declination) * math.cos(hourAngle),
    );
    final azimuth = math.atan2(
      -math.sin(hourAngle),
      math.tan(declination) * math.cos(latitude) -
          math.sin(latitude) * math.cos(hourAngle),
    );
    return (
      azimuth: _normalizeDegrees(astro_base.toDeg(azimuth)),
      elevation: astro_base.toDeg(elevation),
    );
  }

  @override
  Future<LunarIllumination> lunarIllumination(DateTime atUtc) async {
    final utc = atUtc.toUtc();
    final jdUt = _julianDay(utc);
    final jde = jdUt + _approximateDeltaTSeconds(utc) / 86400;
    final moon = astro_moon.position(jde);
    final sunLongitude = astro_solar.apparentLongitude(
      astro_julian.j2000Century(jde),
    );
    final cycle = _normalizeRadiansPositive(moon.lon - sunLongitude);
    final sunDistanceKilometers =
        astro_solar.radius(astro_julian.j2000Century(jde)) *
        _astronomicalUnitKilometers;
    final rawPhaseAngle = astro_moon_illum.phaseAngleEcl(
      moon.lon,
      moon.lat,
      moon.delta,
      sunLongitude,
      sunDistanceKilometers,
    );
    final phaseAngle = math.acos(math.cos(rawPhaseAngle));
    return LunarIllumination(
      fraction: astro_moon_illum.illuminated(phaseAngle).clamp(0, 1),
      phaseAngleDegrees: astro_base.toDeg(phaseAngle),
      phaseCycleDegrees: astro_base.toDeg(cycle),
      isWaxing: cycle < math.pi,
    );
  }

  @override
  Future<RiseSetTransit> riseSet({
    required SolarSystemBody body,
    required DateTime localDate,
    required ObserverLocation observer,
  }) async {
    final bounds = _localDayBounds(localDate, observer.ianaTimeZone);
    final threshold = switch (body) {
      SolarSystemBody.sun => -50 / 60,
      SolarSystemBody.moon => 0.125,
      _ => -34 / 60,
    };
    final scan = _scan(
      body: body,
      observer: observer,
      startUtc: bounds.start,
      endUtc: bounds.end,
      thresholdDegrees: threshold,
    );
    return RiseSetTransit(
      riseUtc: scan.rise,
      transitUtc: scan.transit,
      setUtc: scan.set,
      maximumElevationDegrees: scan.maximumElevation,
      state: scan.state,
      horizonAltitudeDegrees: threshold,
    );
  }

  @override
  Future<TwilightTimes> twilight({
    required DateTime localDate,
    required ObserverLocation observer,
  }) async {
    final bounds = _localDayBounds(localDate, observer.ianaTimeZone);
    final sunrise = _scan(
      body: SolarSystemBody.sun,
      observer: observer,
      startUtc: bounds.start,
      endUtc: bounds.end,
      thresholdDegrees: -50 / 60,
    );
    final civil = _scan(
      body: SolarSystemBody.sun,
      observer: observer,
      startUtc: bounds.start,
      endUtc: bounds.end,
      thresholdDegrees: -6,
    );
    final nautical = _scan(
      body: SolarSystemBody.sun,
      observer: observer,
      startUtc: bounds.start,
      endUtc: bounds.end,
      thresholdDegrees: -12,
    );
    final astronomical = _scan(
      body: SolarSystemBody.sun,
      observer: observer,
      startUtc: bounds.start,
      endUtc: bounds.end,
      thresholdDegrees: -18,
    );
    return TwilightTimes(
      localDayStartUtc: bounds.start,
      localDayEndUtc: bounds.end,
      sunriseUtc: sunrise.rise,
      solarTransitUtc: sunrise.transit,
      sunsetUtc: sunrise.set,
      maximumSolarElevationDegrees: sunrise.maximumElevation,
      civilDawnUtc: civil.rise,
      civilDuskUtc: civil.set,
      nauticalDawnUtc: nautical.rise,
      nauticalDuskUtc: nautical.set,
      astronomicalDawnUtc: astronomical.rise,
      astronomicalDuskUtc: astronomical.set,
      sunriseState: sunrise.state,
      civilState: civil.state,
      nauticalState: nautical.state,
      astronomicalState: astronomical.state,
      astronomicalDarkness: _belowThresholdIntervals(
        bounds.start,
        bounds.end,
        astronomical,
      ),
    );
  }

  ({DateTime start, DateTime end}) _localDayBounds(
    DateTime localDate,
    String ianaTimeZone,
  ) {
    final zone = timezone.getLocation(ianaTimeZone);
    final start = timezone.TZDateTime(
      zone,
      localDate.year,
      localDate.month,
      localDate.day,
    );
    final end = timezone.TZDateTime(
      zone,
      localDate.year,
      localDate.month,
      localDate.day + 1,
    );
    return (start: start.toUtc(), end: end.toUtc());
  }

  _EventScan _scan({
    required SolarSystemBody body,
    required ObserverLocation observer,
    required DateTime startUtc,
    required DateTime endUtc,
    required double thresholdDegrees,
  }) {
    double elevation(DateTime at) => _positionSync(
      body: body,
      atUtc: at,
      observer: observer,
    ).horizontal.elevationDegrees;

    final crossings = <({DateTime at, bool rising})>[];
    var previousAt = startUtc;
    var previousValue = elevation(previousAt) - thresholdDegrees;
    var minimum = previousValue;
    var maximum = previousValue;
    var highestAt = startUtc;
    var highestElevation = previousValue + thresholdDegrees;
    for (
      var at = startUtc.add(_sampleStep);
      !at.isAfter(endUtc);
      at = at.add(_sampleStep)
    ) {
      if (at.isAfter(endUtc)) break;
      final currentElevation = elevation(at);
      final currentValue = currentElevation - thresholdDegrees;
      minimum = math.min(minimum, currentValue);
      maximum = math.max(maximum, currentValue);
      if (currentElevation > highestElevation) {
        highestElevation = currentElevation;
        highestAt = at;
      }
      if ((previousValue <= 0 && currentValue > 0) ||
          (previousValue >= 0 && currentValue < 0)) {
        crossings.add((
          at: _refineCrossing(previousAt, at, thresholdDegrees, elevation),
          rising: currentValue > previousValue,
        ));
      }
      previousAt = at;
      previousValue = currentValue;
    }
    final transit = _refineMaximum(startUtc, endUtc, highestAt, elevation);
    final state = crossings.isNotEmpty
        ? HorizonEventState.normal
        : minimum >= 0
        ? HorizonEventState.alwaysAbove
        : HorizonEventState.alwaysBelow;
    return _EventScan(
      rise: crossings.where((event) => event.rising).firstOrNull?.at,
      set: crossings.where((event) => !event.rising).firstOrNull?.at,
      transit: transit.at,
      maximumElevation: transit.elevation,
      state: state,
      startsBelow: elevation(startUtc) < thresholdDegrees,
    );
  }

  DateTime _refineCrossing(
    DateTime left,
    DateTime right,
    double threshold,
    double Function(DateTime) elevation,
  ) {
    final startsBelow = elevation(left) < threshold;
    for (var iteration = 0; iteration < 24; iteration++) {
      final middle = DateTime.fromMicrosecondsSinceEpoch(
        (left.microsecondsSinceEpoch + right.microsecondsSinceEpoch) ~/ 2,
        isUtc: true,
      );
      if ((elevation(middle) < threshold) == startsBelow) {
        left = middle;
      } else {
        right = middle;
      }
    }
    return DateTime.fromMicrosecondsSinceEpoch(
      (left.microsecondsSinceEpoch + right.microsecondsSinceEpoch) ~/ 2,
      isUtc: true,
    );
  }

  ({DateTime at, double elevation}) _refineMaximum(
    DateTime dayStart,
    DateTime dayEnd,
    DateTime sampledMaximum,
    double Function(DateTime) elevation,
  ) {
    var left = sampledMaximum.subtract(_sampleStep);
    var right = sampledMaximum.add(_sampleStep);
    if (left.isBefore(dayStart)) left = dayStart;
    if (right.isAfter(dayEnd)) right = dayEnd;
    for (var iteration = 0; iteration < 28; iteration++) {
      final span = right.microsecondsSinceEpoch - left.microsecondsSinceEpoch;
      final a = DateTime.fromMicrosecondsSinceEpoch(
        left.microsecondsSinceEpoch + span ~/ 3,
        isUtc: true,
      );
      final b = DateTime.fromMicrosecondsSinceEpoch(
        right.microsecondsSinceEpoch - span ~/ 3,
        isUtc: true,
      );
      if (elevation(a) < elevation(b)) {
        left = a;
      } else {
        right = b;
      }
    }
    final at = DateTime.fromMicrosecondsSinceEpoch(
      (left.microsecondsSinceEpoch + right.microsecondsSinceEpoch) ~/ 2,
      isUtc: true,
    );
    return (at: at, elevation: elevation(at));
  }

  List<AstronomicalInterval> _belowThresholdIntervals(
    DateTime start,
    DateTime end,
    _EventScan scan,
  ) {
    if (scan.state == HorizonEventState.alwaysAbove) return const [];
    if (scan.state == HorizonEventState.alwaysBelow) {
      return [AstronomicalInterval(startUtc: start, endUtc: end)];
    }
    final intervals = <AstronomicalInterval>[];
    if (scan.startsBelow && scan.rise != null) {
      intervals.add(AstronomicalInterval(startUtc: start, endUtc: scan.rise!));
    }
    if (scan.set != null) {
      intervals.add(
        AstronomicalInterval(
          startUtc: scan.set!,
          endUtc: scan.rise != null && scan.rise!.isAfter(scan.set!)
              ? scan.rise!
              : end,
        ),
      );
    }
    return intervals
        .where((interval) => !interval.duration.isNegative)
        .toList();
  }

  double _julianDay(DateTime utc) {
    final seconds =
        utc.hour * 3600 + utc.minute * 60 + utc.second + utc.millisecond / 1000;
    return astro_julian.calendarGregorianToJD(
      utc.year,
      utc.month,
      utc.day + seconds / 86400,
    );
  }

  double _approximateDeltaTSeconds(DateTime utc) {
    final year = utc.year + (utc.month - 0.5) / 12;
    final t = year - 2000;
    return 62.92 + 0.32217 * t + 0.005589 * t * t;
  }

  double _normalizeRadians(double value) {
    var normalized = value % (2 * math.pi);
    if (normalized > math.pi) normalized -= 2 * math.pi;
    if (normalized < -math.pi) normalized += 2 * math.pi;
    return normalized;
  }

  double _normalizeRadiansPositive(double value) {
    final normalized = value % (2 * math.pi);
    return normalized < 0 ? normalized + 2 * math.pi : normalized;
  }

  double _normalizeDegrees(double value) {
    final normalized = value % 360;
    return normalized < 0 ? normalized + 360 : normalized;
  }
}

class _EventScan {
  const _EventScan({
    required this.rise,
    required this.transit,
    required this.set,
    required this.maximumElevation,
    required this.state,
    required this.startsBelow,
  });

  final DateTime? rise;
  final DateTime? transit;
  final DateTime? set;
  final double? maximumElevation;
  final HorizonEventState state;
  final bool startsBelow;
}
