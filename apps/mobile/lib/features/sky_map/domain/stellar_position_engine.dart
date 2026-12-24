import 'dart:math' as math;

import 'package:astronomia/base.dart' as astro_base;
import 'package:astronomia/julian.dart' as astro_julian;
import 'package:astronomia/precess.dart' as astro_precess;
import 'package:astronomia/sidereal.dart' as astro_sidereal;

import '../../astronomy/domain/astronomy_engine.dart';
import '../../location/domain/observer_location.dart';
import 'star_catalog.dart';

class StellarPosition {
  const StellarPosition({
    required this.star,
    required this.atUtc,
    required this.catalogCoordinates,
    required this.meanCoordinatesOfDate,
    required this.horizontal,
    required this.methodVersion,
  });

  final StarCatalogEntry star;
  final DateTime atUtc;
  final EquatorialCoordinates catalogCoordinates;
  final EquatorialCoordinates meanCoordinatesOfDate;
  final HorizontalCoordinates horizontal;
  final String methodVersion;

  bool get isAboveHorizon => horizontal.isAboveGeometricHorizon;
}

class StellarPositionEngine {
  const StellarPositionEngine();

  static const methodVersion = 'bsc5p-pm-precession-iau1976-v1';
  static const minimumYear = 1900;
  static const maximumYear = 2100;

  StellarPosition position({
    required StarCatalogEntry star,
    required DateTime atUtc,
    required ObserverLocation observer,
  }) {
    final utc = atUtc.toUtc();
    if (utc.year < minimumYear || utc.year > maximumYear) {
      throw RangeError('Validated stellar range is $minimumYear–$maximumYear.');
    }
    final jd = 2440587.5 + utc.millisecondsSinceEpoch / 86400000;
    final targetEpoch = astro_julian.jdeToJulianYear(jd);
    final dec0 = astro_base.toRad(star.declinationDegreesJ2000);
    final cosDec = math.cos(dec0);
    final pmRa =
        star.properMotionRaCosDecArcsecPerYear == null || cosDec.abs() < 1e-8
        ? 0.0
        : astro_base.toRad(
            star.properMotionRaCosDecArcsecPerYear! / 3600 / cosDec,
          );
    final pmDec = astro_base.toRad(
      (star.properMotionDecArcsecPerYear ?? 0) / 3600,
    );
    final mean = astro_precess.position(
      astro_base.toRad(star.rightAscensionDegreesJ2000),
      dec0,
      star.epochJulianYear,
      targetEpoch,
      pmRa,
      pmDec,
    );
    final horizontal = horizontalFromMeanEquatorial(
      rightAscensionDegrees: astro_base.toDeg(mean.ra),
      declinationDegrees: astro_base.toDeg(mean.dec),
      atUtc: utc,
      observer: observer,
    );
    return StellarPosition(
      star: star,
      atUtc: utc,
      catalogCoordinates: EquatorialCoordinates(
        rightAscensionDegrees: star.rightAscensionDegreesJ2000,
        declinationDegrees: star.declinationDegreesJ2000,
        frame: 'BSC5P J2000 catalog coordinates',
        epoch: 'J2000.0',
        isTopocentric: false,
      ),
      meanCoordinatesOfDate: EquatorialCoordinates(
        rightAscensionDegrees: _normalizeDegrees(astro_base.toDeg(mean.ra)),
        declinationDegrees: astro_base.toDeg(mean.dec),
        frame: 'mean equator and equinox of date (not apparent)',
        epoch: targetEpoch.toStringAsFixed(5),
        isTopocentric: false,
      ),
      horizontal: horizontal,
      methodVersion: methodVersion,
    );
  }

  HorizontalCoordinates horizontalFromMeanEquatorial({
    required double rightAscensionDegrees,
    required double declinationDegrees,
    required DateTime atUtc,
    required ObserverLocation observer,
  }) {
    final utc = atUtc.toUtc();
    final jd = 2440587.5 + utc.millisecondsSinceEpoch / 86400000;
    final rightAscension = astro_base.toRad(rightAscensionDegrees);
    final declination = astro_base.toRad(declinationDegrees);
    final localSidereal =
        astro_sidereal.mean(jd) / 86400 * 2 * math.pi +
        astro_base.toRad(observer.longitudeDegrees);
    final hourAngle = _normalizeRadians(localSidereal - rightAscension);
    final latitude = astro_base.toRad(observer.latitudeDegrees);
    final sinElevation =
        math.sin(latitude) * math.sin(declination) +
        math.cos(latitude) * math.cos(declination) * math.cos(hourAngle);
    final elevation = math.asin(sinElevation.clamp(-1.0, 1.0));
    final azimuth = math.atan2(
      math.sin(hourAngle),
      math.cos(hourAngle) * math.sin(latitude) -
          math.tan(declination) * math.cos(latitude),
    );
    return HorizontalCoordinates(
      azimuthDegreesTrueNorth: _normalizeDegrees(
        astro_base.toDeg(azimuth) + 180,
      ),
      elevationDegrees: astro_base.toDeg(elevation),
      refraction: AtmosphericRefraction.none,
    );
  }

  static double angularSeparationDegrees(
    EquatorialCoordinates first,
    EquatorialCoordinates second,
  ) {
    final ra1 = astro_base.toRad(first.rightAscensionDegrees);
    final ra2 = astro_base.toRad(second.rightAscensionDegrees);
    final dec1 = astro_base.toRad(first.declinationDegrees);
    final dec2 = astro_base.toRad(second.declinationDegrees);
    final cosine =
        math.sin(dec1) * math.sin(dec2) +
        math.cos(dec1) * math.cos(dec2) * math.cos(ra1 - ra2);
    return astro_base.toDeg(math.acos(cosine.clamp(-1.0, 1.0)));
  }

  static double _normalizeRadians(double value) {
    final normalized = value % (2 * math.pi);
    return normalized < 0 ? normalized + 2 * math.pi : normalized;
  }

  static double _normalizeDegrees(double value) {
    final normalized = value % 360;
    return normalized < 0 ? normalized + 360 : normalized;
  }
}
