import 'package:astravela/features/astronomy/data/meeus_astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/observation_window_calculator.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:astravela/features/weather/domain/weather_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = MeeusAstronomyEngine();
  const calculator = ObservationWindowCalculator();

  test('geometry and weather-estimated visibility remain distinct', () async {
    final samples = <ObservationSample>[];
    for (var index = 0; index < 3; index++) {
      final at = DateTime.utc(2025, 1, 15, 1 + index);
      samples.add(
        ObservationSample(
          atUtc: at,
          target: await engine.position(
            body: SolarSystemBody.jupiter,
            atUtc: at,
            observer: _observer,
          ),
          moon: await engine.position(
            body: SolarSystemBody.moon,
            atUtc: at,
            observer: _observer,
          ),
          lunarIlluminationFraction: 0.98,
          isAstronomicallyDark: true,
          weather: _weather(at, cloud: index == 1 ? 90 : 10),
        ),
      );
    }
    final result = calculator.calculate(
      samples,
      const TargetObservationProfile(minimumElevationDegrees: 0),
    );
    expect(result.geometricWindows, hasLength(1));
    expect(result.geometricWindows.single.sampleCount, 3);
    expect(result.weatherEstimatedWindows, hasLength(2));
    expect(
      result.weatherEstimatedWindows.every((window) => window.sampleCount == 1),
      isTrue,
    );
    expect(result.weatherCoverageFraction, 1);
  });

  test('missing weather never becomes a favorable estimate', () async {
    final at = DateTime.utc(2025, 1, 15, 2);
    final result = calculator.calculate([
      ObservationSample(
        atUtc: at,
        target: await engine.position(
          body: SolarSystemBody.jupiter,
          atUtc: at,
          observer: _observer,
        ),
        moon: await engine.position(
          body: SolarSystemBody.moon,
          atUtc: at,
          observer: _observer,
        ),
        lunarIlluminationFraction: 0.1,
        isAstronomicallyDark: true,
      ),
    ], const TargetObservationProfile(minimumElevationDegrees: 0));
    expect(result.geometricWindows, hasLength(1));
    expect(result.weatherEstimatedWindows, isEmpty);
    expect(result.weatherCoverageFraction, 0);
  });
}

WeatherHour _weather(DateTime at, {required double cloud}) => WeatherHour(
  atUtc: at,
  temperatureCelsius: 10,
  relativeHumidityPercent: 50,
  cloudCoverPercent: cloud,
  cloudCoverLowPercent: cloud,
  cloudCoverMidPercent: 0,
  cloudCoverHighPercent: 0,
  windSpeedKph: 5,
  windDirectionDegrees: 0,
  precipitationMillimeters: 0,
  visibilityMeters: 10000,
  dewPointCelsius: 2,
);

const _observer = ObserverLocation(
  id: 'mexico',
  label: 'Montemorelos',
  latitudeDegrees: 25.1892,
  longitudeDegrees: -99.8281,
  elevationMeters: 430,
  ianaTimeZone: 'America/Monterrey',
);
