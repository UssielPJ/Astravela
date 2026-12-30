import 'dart:math' as math;

import '../../weather/domain/weather_models.dart';
import 'astronomy_engine.dart';

enum ObservationPhenomenon {
  planet,
  conjunction,
  meteorShower,
  eclipse,
  issPass,
}

/// Factors are deliberately phenomenon-specific. This is a planning filter,
/// not AstroScore and not a claim about seeing, transparency or sky class.
class PhenomenonObservationProfile {
  const PhenomenonObservationProfile({
    required this.phenomenon,
    this.minimumElevationDegrees = 20,
    this.minimumMoonSeparationDegrees,
    this.maximumCloudCoverPercent,
    this.maximumPrecipitationMillimeters,
    this.requireAstronomicalDarkness = true,
  });

  final ObservationPhenomenon phenomenon;
  final double minimumElevationDegrees;
  final double? minimumMoonSeparationDegrees;
  final double? maximumCloudCoverPercent;
  final double? maximumPrecipitationMillimeters;
  final bool requireAstronomicalDarkness;

  static const planet = PhenomenonObservationProfile(
    phenomenon: ObservationPhenomenon.planet,
    minimumMoonSeparationDegrees: 30,
    maximumCloudCoverPercent: 60,
    maximumPrecipitationMillimeters: 0.2,
  );
  static const conjunction = PhenomenonObservationProfile(
    phenomenon: ObservationPhenomenon.conjunction,
    minimumElevationDegrees: 10,
    maximumCloudCoverPercent: 70,
    maximumPrecipitationMillimeters: 0.2,
  );
  static const meteorShower = PhenomenonObservationProfile(
    phenomenon: ObservationPhenomenon.meteorShower,
    minimumElevationDegrees: 15,
    maximumCloudCoverPercent: 50,
    maximumPrecipitationMillimeters: 0.1,
  );
  static const eclipse = PhenomenonObservationProfile(
    phenomenon: ObservationPhenomenon.eclipse,
    minimumElevationDegrees: 0,
    requireAstronomicalDarkness: false,
  );
  static const issPass = PhenomenonObservationProfile(
    phenomenon: ObservationPhenomenon.issPass,
    minimumElevationDegrees: 10,
    requireAstronomicalDarkness: false,
  );

  TargetObservationProfile toTargetProfile() => TargetObservationProfile(
    minimumElevationDegrees: minimumElevationDegrees,
    minimumMoonSeparationDegrees: minimumMoonSeparationDegrees ?? 0,
    maximumCloudCoverPercent: maximumCloudCoverPercent ?? 100,
    maximumPrecipitationMillimeters:
        maximumPrecipitationMillimeters ?? double.infinity,
    requireAstronomicalDarkness: requireAstronomicalDarkness,
  );
}

enum ObservationAssessmentKind { geometric, weatherEstimated }

class TargetObservationProfile {
  const TargetObservationProfile({
    this.minimumElevationDegrees = 20,
    this.minimumMoonSeparationDegrees = 30,
    this.maximumCloudCoverPercent = 60,
    this.maximumPrecipitationMillimeters = 0.2,
    this.requireAstronomicalDarkness = true,
  });

  final double minimumElevationDegrees;
  final double minimumMoonSeparationDegrees;
  final double maximumCloudCoverPercent;
  final double maximumPrecipitationMillimeters;
  final bool requireAstronomicalDarkness;
}

class ObservationSample {
  const ObservationSample({
    required this.atUtc,
    required this.target,
    required this.moon,
    required this.lunarIlluminationFraction,
    required this.isAstronomicallyDark,
    this.weather,
    this.weatherValidUntilUtc,
  });

  final DateTime atUtc;
  final BodyPosition target;
  final BodyPosition moon;
  final double lunarIlluminationFraction;
  final bool isAstronomicallyDark;
  final WeatherHour? weather;

  /// Provider horizon. A weather estimate is never extended beyond it.
  final DateTime? weatherValidUntilUtc;
}

class CalculatedObservationWindow {
  const CalculatedObservationWindow({
    required this.startUtc,
    required this.endUtc,
    required this.kind,
    required this.sampleCount,
  });

  final DateTime startUtc;
  final DateTime endUtc;
  final ObservationAssessmentKind kind;
  final int sampleCount;
}

class ObservationWindowResult {
  const ObservationWindowResult({
    required this.geometricWindows,
    required this.weatherEstimatedWindows,
    required this.weatherCoverageFraction,
  });

  final List<CalculatedObservationWindow> geometricWindows;
  final List<CalculatedObservationWindow> weatherEstimatedWindows;
  final double weatherCoverageFraction;
}

class ObservationWindowCalculator {
  const ObservationWindowCalculator();

  ObservationWindowResult calculate(
    List<ObservationSample> samples,
    TargetObservationProfile profile,
  ) {
    final ordered = [...samples]
      ..sort((left, right) => left.atUtc.compareTo(right.atUtc));
    final geometric = <ObservationSample>[];
    final weatherEstimated = <ObservationSample>[];
    var weatherAvailable = 0;
    for (final sample in ordered) {
      final geometryPass =
          sample.target.horizontal.elevationDegrees >=
              profile.minimumElevationDegrees &&
          (!profile.requireAstronomicalDarkness || sample.isAstronomicallyDark);
      if (!geometryPass) continue;
      geometric.add(sample);
      final weather = sample.weather;
      if (weather == null || weather.cloudCoverPercent == null) continue;
      if (sample.weatherValidUntilUtc != null &&
          sample.atUtc.isAfter(sample.weatherValidUntilUtc!)) {
        continue;
      }
      weatherAvailable++;
      final separation = angularSeparationDegrees(
        sample.target.equatorial,
        sample.moon.equatorial,
      );
      final moonPass =
          sample.lunarIlluminationFraction < 0.15 ||
          separation >= profile.minimumMoonSeparationDegrees;
      final cloudPass =
          weather.cloudCoverPercent! <= profile.maximumCloudCoverPercent;
      final precipitationPass =
          weather.precipitationMillimeters == null ||
          weather.precipitationMillimeters! <=
              profile.maximumPrecipitationMillimeters;
      if (moonPass && cloudPass && precipitationPass) {
        weatherEstimated.add(sample);
      }
    }
    return ObservationWindowResult(
      geometricWindows: _group(geometric, ObservationAssessmentKind.geometric),
      weatherEstimatedWindows: _group(
        weatherEstimated,
        ObservationAssessmentKind.weatherEstimated,
      ),
      weatherCoverageFraction: geometric.isEmpty
          ? 0
          : weatherAvailable / geometric.length,
    );
  }

  double angularSeparationDegrees(
    EquatorialCoordinates first,
    EquatorialCoordinates second,
  ) {
    final ra1 = first.rightAscensionDegrees * math.pi / 180;
    final ra2 = second.rightAscensionDegrees * math.pi / 180;
    final dec1 = first.declinationDegrees * math.pi / 180;
    final dec2 = second.declinationDegrees * math.pi / 180;
    final cosine =
        math.sin(dec1) * math.sin(dec2) +
        math.cos(dec1) * math.cos(dec2) * math.cos(ra1 - ra2);
    return math.acos(cosine.clamp(-1, 1)) * 180 / math.pi;
  }

  List<CalculatedObservationWindow> _group(
    List<ObservationSample> passing,
    ObservationAssessmentKind kind,
  ) {
    if (passing.isEmpty) return const [];
    final windows = <CalculatedObservationWindow>[];
    var start = passing.first.atUtc;
    var previous = passing.first.atUtc;
    var count = 1;
    for (final sample in passing.skip(1)) {
      if (sample.atUtc.difference(previous) > const Duration(minutes: 90)) {
        windows.add(
          CalculatedObservationWindow(
            startUtc: start,
            endUtc: previous,
            kind: kind,
            sampleCount: count,
          ),
        );
        start = sample.atUtc;
        count = 0;
      }
      previous = sample.atUtc;
      count++;
    }
    windows.add(
      CalculatedObservationWindow(
        startUtc: start,
        endUtc: previous,
        kind: kind,
        sampleCount: count,
      ),
    );
    return List.unmodifiable(windows);
  }
}
