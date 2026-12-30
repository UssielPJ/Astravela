import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/network/resilient_http_client.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../core/time/local_time_service.dart';
import '../../astronomy/data/meeus_astronomy_engine.dart';
import '../../astronomy/domain/astronomy_engine.dart';
import '../../astronomy/domain/observation_window_calculator.dart';
import '../../events/data/event_repository.dart';
import '../../events/data/eclipse_event_provider.dart';
import '../../events/domain/astronomical_event.dart';
import '../../location/data/location_repository.dart';
import '../../location/data/geolocator_location_source.dart';
import '../../location/domain/automatic_location.dart';
import '../../location/domain/observer_location.dart';
import '../../weather/data/open_meteo_weather_client.dart';
import '../../weather/data/weather_repository.dart';
import '../../weather/domain/weather_models.dart';
import '../data/observatory_repository.dart';
import '../domain/observatory_models.dart';

enum HomeStatus { loading, ready, empty, offline, error }

class HomeState {
  const HomeState({
    required this.status,
    this.snapshot,
    this.selectedHourIndex = 3,
    this.localDateTimeLabel,
    this.message,
    this.refreshingWeather = false,
  });

  final HomeStatus status;
  final HomeSnapshot? snapshot;
  final int selectedHourIndex;
  final String? localDateTimeLabel;
  final String? message;
  final bool refreshingWeather;

  ObservationHour? get selectedHour {
    final data = snapshot;
    if (data == null || data.hours.isEmpty) return null;
    return data.hours[selectedHourIndex.clamp(0, data.hours.length - 1)];
  }

  HomeState copyWith({
    HomeStatus? status,
    HomeSnapshot? snapshot,
    int? selectedHourIndex,
    String? localDateTimeLabel,
    String? message,
    bool? refreshingWeather,
  }) => HomeState(
    status: status ?? this.status,
    snapshot: snapshot ?? this.snapshot,
    selectedHourIndex: selectedHourIndex ?? this.selectedHourIndex,
    localDateTimeLabel: localDateTimeLabel ?? this.localDateTimeLabel,
    message: message ?? this.message,
    refreshingWeather: refreshingWeather ?? this.refreshingWeather,
  );
}

final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => const SharedPreferencesKeyValueStore(),
);

final rawHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => OpenMeteoLocationRepository(
    ref.watch(keyValueStoreProvider),
    ResilientHttpClient(ref.watch(rawHttpClientProvider)),
  ),
);

final automaticLocationSourceProvider = Provider<AutomaticLocationSource>(
  (ref) => const GeolocatorLocationSource(),
);

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => CachedWeatherRepository(
    OpenMeteoWeatherClient(
      ResilientHttpClient(ref.watch(rawHttpClientProvider)),
    ),
    ref.watch(keyValueStoreProvider),
  ),
);

final localTimeServiceProvider = Provider<LocalTimeService>(
  (ref) => LocalTimeService(),
);

final observatoryRepositoryProvider = Provider<ObservatoryRepository>(
  (ref) => FakeObservatoryRepository(),
);

final astronomyEngineProvider = Provider<AstronomyEngine>(
  (ref) => MeeusAstronomyEngine(),
);

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => CachedEventRepository([
    const LocalCalculatedEventProvider(),
    ImoMeteorShowerProvider(),
    NasaGlobalEclipseProvider(),
    PlanetaryCalculatedEventProvider(ref.watch(astronomyEngineProvider)),
  ], ref.watch(keyValueStoreProvider)),
);

final favoriteEventStoreProvider = Provider<FavoriteEventStore>(
  (ref) => FavoriteEventStore(ref.watch(keyValueStoreProvider)),
);

final observationWindowCalculatorProvider =
    Provider<ObservationWindowCalculator>(
      (ref) => const ObservationWindowCalculator(),
    );

final homeControllerProvider = NotifierProvider<HomeController, HomeState>(
  HomeController.new,
);

class HomeController extends Notifier<HomeState> {
  Timer? _clockTimer;
  final Map<String, Future<BodyPosition>> _positionCache = {};

  @override
  HomeState build() {
    _clockTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _updateLocalClock(),
    );
    ref.onDispose(() => _clockTimer?.cancel());
    Future<void>.microtask(load);
    return const HomeState(status: HomeStatus.loading);
  }

  Future<void> load({bool forceWeather = false}) async {
    final previous = state.snapshot;
    state = state.copyWith(
      status: previous == null ? HomeStatus.loading : HomeStatus.ready,
      refreshingWeather: previous != null,
    );
    try {
      final base = await ref.read(observatoryRepositoryProvider).loadHome();
      final location = await ref
          .read(locationRepositoryProvider)
          .currentLocation();
      final featured = await _featuredEvent(location);
      final currentBase = featured == null
          ? base
          : _replaceEvent(base, featured);
      if (location == null) {
        state = HomeState(
          status: currentBase.hours.isEmpty
              ? HomeStatus.empty
              : HomeStatus.ready,
          snapshot: currentBase,
          localDateTimeLabel: ref
              .read(localTimeServiceProvider)
              .formatDateTime(
                DateTime.now(),
                currentBase.location.ianaTimeZone,
              ),
        );
        return;
      }

      try {
        final result = await ref
            .read(weatherRepositoryProvider)
            .load(location, forceRefresh: forceWeather);
        final snapshot = await _withWeather(currentBase, location, result);
        state = HomeState(
          status: snapshot.hours.isEmpty ? HomeStatus.empty : HomeStatus.ready,
          snapshot: snapshot,
          selectedHourIndex: snapshot.hours.length > 3 ? 3 : 0,
          localDateTimeLabel: ref
              .read(localTimeServiceProvider)
              .formatDateTime(DateTime.now(), location.ianaTimeZone),
        );
      } on Exception catch (error) {
        final snapshot = _withWeatherUnavailable(currentBase, location, error);
        state = HomeState(
          status: HomeStatus.ready,
          snapshot: snapshot,
          localDateTimeLabel: ref
              .read(localTimeServiceProvider)
              .formatDateTime(DateTime.now(), location.ianaTimeZone),
        );
      }
    } on Exception catch (error) {
      state = HomeState(status: HomeStatus.error, message: error.toString());
    }
  }

  Future<List<ObserverLocation>> searchLocations(String query) =>
      ref.read(locationRepositoryProvider).search(query);

  Future<void> selectLocation(ObserverLocation location) async {
    await ref.read(locationRepositoryProvider).select(location);
    await load(forceWeather: true);
  }

  Future<void> refreshWeather() => load(forceWeather: true);

  void selectHour(int index) {
    final snapshot = state.snapshot;
    if (snapshot == null || index < 0 || index >= snapshot.hours.length) return;
    state = state.copyWith(selectedHourIndex: index);
  }

  void _updateLocalClock() {
    final snapshot = state.snapshot;
    if (snapshot == null) return;
    state = state.copyWith(
      localDateTimeLabel: ref
          .read(localTimeServiceProvider)
          .formatDateTime(DateTime.now(), snapshot.location.ianaTimeZone),
    );
  }

  Future<HomeSnapshot> _withWeather(
    HomeSnapshot base,
    ObserverLocation location,
    WeatherLoadResult result,
  ) async {
    final time = ref.read(localTimeServiceProvider);
    final cutoff = DateTime.now().toUtc().subtract(const Duration(hours: 1));
    var weatherHours = result.forecast.hours
        .where((hour) => !hour.atUtc.isBefore(cutoff))
        .take(48)
        .toList(growable: false);
    if (weatherHours.isEmpty) {
      weatherHours = result.forecast.hours.take(48).toList(growable: false);
    }
    final demoHours = base.hours;
    final merged = <ObservationHour>[];
    final engine = ref.read(astronomyEngineProvider);
    final planetSamples = <SolarSystemBody, List<ObservationSample>>{};
    for (var index = 0; index < weatherHours.length; index++) {
      final weather = weatherHours[index];
      final demo = demoHours[index % demoHours.length];
      final bodies = <SolarSystemBody>[
        SolarSystemBody.sun,
        SolarSystemBody.moon,
        SolarSystemBody.mercury,
        SolarSystemBody.venus,
        SolarSystemBody.mars,
        SolarSystemBody.jupiter,
        SolarSystemBody.saturn,
        SolarSystemBody.uranus,
        SolarSystemBody.neptune,
      ];
      final astronomy = await Future.wait(
        bodies.map(
          (body) => _cachedPosition(engine, body, weather.atUtc, location),
        ),
      );
      final lunar = await engine.lunarIllumination(weather.atUtc);
      final sun = astronomy[0];
      final moon = astronomy[1];
      for (var bodyIndex = 2; bodyIndex < bodies.length; bodyIndex++) {
        planetSamples
            .putIfAbsent(bodies[bodyIndex], () => <ObservationSample>[])
            .add(
              ObservationSample(
                atUtc: weather.atUtc,
                target: astronomy[bodyIndex],
                moon: moon,
                lunarIlluminationFraction: lunar.fraction,
                isAstronomicallyDark: sun.horizontal.elevationDegrees <= -18,
                weather: weather,
              ),
            );
      }
      if (index < 8) {
        merged.add(
          ObservationHour(
            localTimeLabel: time.formatHour(
              weather.atUtc,
              location.ianaTimeZone,
            ),
            score: demo.score,
            cloudPercent:
                weather.cloudCoverPercent?.round().clamp(0, 100) ??
                demo.cloudPercent,
            moonIlluminationPercent: (lunar.fraction * 100).round(),
            darknessPercent: sun.horizontal.elevationDegrees <= -18 ? 100 : 0,
            summary: demo.summary,
            atUtc: weather.atUtc,
            temperatureCelsius: weather.temperatureCelsius,
            relativeHumidityPercent: weather.relativeHumidityPercent,
            cloudCoverLowPercent: weather.cloudCoverLowPercent,
            cloudCoverMidPercent: weather.cloudCoverMidPercent,
            cloudCoverHighPercent: weather.cloudCoverHighPercent,
            windSpeedKph: weather.windSpeedKph,
            windDirectionDegrees: weather.windDirectionDegrees,
            precipitationMillimeters: weather.precipitationMillimeters,
            visibilityMeters: weather.visibilityMeters,
            dewPointCelsius: weather.dewPointCelsius,
            sunAzimuthDegrees: sun.horizontal.azimuthDegreesTrueNorth,
            sunElevationDegrees: sun.horizontal.elevationDegrees,
            moonAzimuthDegrees: moon.horizontal.azimuthDegreesTrueNorth,
            moonElevationDegrees: moon.horizontal.elevationDegrees,
            isAstronomicallyDark: sun.horizontal.elevationDegrees <= -18,
            planetPositions: [
              for (var bodyIndex = 2; bodyIndex < bodies.length; bodyIndex++)
                CalculatedPlanetPosition(
                  name: _bodyLabel(bodies[bodyIndex]),
                  azimuthDegrees:
                      astronomy[bodyIndex].horizontal.azimuthDegreesTrueNorth,
                  elevationDegrees:
                      astronomy[bodyIndex].horizontal.elevationDegrees,
                  distanceAstronomicalUnits:
                      astronomy[bodyIndex].distanceAstronomicalUnits,
                ),
            ],
          ),
        );
      }
    }
    final localFirst = weatherHours.isEmpty
        ? time.atLocation(DateTime.now(), location.ianaTimeZone)
        : time.atLocation(weatherHours.first.atUtc, location.ianaTimeZone);
    final twilight = await engine.twilight(
      localDate: DateTime(localFirst.year, localFirst.month, localFirst.day),
      observer: location,
    );
    final windowCalculator = ref.read(observationWindowCalculatorProvider);
    final observationWindows = <ObservationWindowSummary>[];
    for (final entry in planetSamples.entries) {
      final result = windowCalculator.calculate(
        entry.value,
        const TargetObservationProfile(),
      );
      final geometric = result.geometricWindows.firstOrNull;
      final estimated = result.weatherEstimatedWindows.firstOrNull;
      observationWindows.add(
        ObservationWindowSummary(
          bodyName: _bodyLabel(entry.key),
          forecastStartUtc: weatherHours.first.atUtc,
          forecastEndUtc: weatherHours.last.atUtc,
          geometricStartUtc: geometric?.startUtc,
          geometricEndUtc: geometric?.endUtc,
          weatherEstimatedStartUtc: estimated?.startUtc,
          weatherEstimatedEndUtc: estimated?.endUtc,
          weatherCoverageFraction: result.weatherCoverageFraction,
        ),
      );
    }
    return HomeSnapshot(
      location: location,
      event: base.event,
      hours: List.unmodifiable(merged),
      objects: base.objects,
      weatherProvenance: result.forecast.provenance,
      weatherIsCached: result.freshness != WeatherFreshness.live,
      weatherIsStale: result.freshness == WeatherFreshness.stale,
      weatherMessage: result.refreshError,
      hasSelectedLocation: true,
      dailyAstronomy: DailyAstronomySummary(
        methodVersion: engine.engineVersion,
        localDayStartUtc: twilight.localDayStartUtc,
        localDayEndUtc: twilight.localDayEndUtc,
        sunriseUtc: twilight.sunriseUtc,
        sunsetUtc: twilight.sunsetUtc,
        astronomicalDawnUtc: twilight.astronomicalDawnUtc,
        astronomicalDuskUtc: twilight.astronomicalDuskUtc,
        sunriseState: twilight.sunriseState.name,
        astronomicalTwilightState: twilight.astronomicalState.name,
      ),
      observationWindows: List.unmodifiable(observationWindows),
    );
  }

  HomeSnapshot _withWeatherUnavailable(
    HomeSnapshot base,
    ObserverLocation location,
    Object error,
  ) => HomeSnapshot(
    location: location,
    event: base.event,
    hours: base.hours,
    objects: base.objects,
    weatherMessage: 'Pronóstico no disponible: $error',
    hasSelectedLocation: true,
  );

  Future<AstronomicalEvent?> _featuredEvent(ObserverLocation? location) async {
    final now = DateTime.now().toUtc();
    final result = await ref
        .read(eventRepositoryProvider)
        .query(now, now.add(const Duration(days: 183)));
    final candidates =
        result.events
            .where((event) => event.status != AstronomicalEventStatus.cancelled)
            .toList(growable: false)
          ..sort((a, b) => a.maximumUtc.compareTo(b.maximumUtc));
    if (candidates.isEmpty) return null;
    final event = candidates.first;
    if (location == null) return event;
    return EventLocalizer(ref.read(astronomyEngineProvider))
        .assess(event, location);
  }

  HomeSnapshot _replaceEvent(HomeSnapshot snapshot, AstronomicalEvent event) =>
      HomeSnapshot(
        location: snapshot.location,
        event: event,
        hours: snapshot.hours,
        objects: snapshot.objects,
        weatherProvenance: snapshot.weatherProvenance,
        weatherIsCached: snapshot.weatherIsCached,
        weatherIsStale: snapshot.weatherIsStale,
        weatherMessage: snapshot.weatherMessage,
        hasSelectedLocation: snapshot.hasSelectedLocation,
        dailyAstronomy: snapshot.dailyAstronomy,
        observationWindows: snapshot.observationWindows,
      );

  String _bodyLabel(SolarSystemBody body) => switch (body) {
    SolarSystemBody.mercury => 'Mercurio',
    SolarSystemBody.venus => 'Venus',
    SolarSystemBody.mars => 'Marte',
    SolarSystemBody.jupiter => 'Júpiter',
    SolarSystemBody.saturn => 'Saturno',
    SolarSystemBody.uranus => 'Urano',
    SolarSystemBody.neptune => 'Neptuno',
    _ => body.name,
  };

  Future<BodyPosition> _cachedPosition(
    AstronomyEngine engine,
    SolarSystemBody body,
    DateTime atUtc,
    ObserverLocation observer,
  ) {
    if (_positionCache.length > 512) _positionCache.clear();
    final key =
        '${engine.engineVersion}|${observer.id}|'
        '${observer.latitudeDegrees}|${observer.longitudeDegrees}|'
        '${observer.elevationMeters}|${atUtc.toUtc().toIso8601String()}|'
        '${body.name}';
    return _positionCache.putIfAbsent(
      key,
      () => engine.position(body: body, atUtc: atUtc, observer: observer),
    );
  }
}
