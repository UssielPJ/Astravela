import 'package:astravela/core/domain/data_provenance.dart';
import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/features/astronomy/data/meeus_astronomy_engine.dart';
import 'package:astravela/features/home/application/home_controller.dart';
import 'package:astravela/features/location/data/location_repository.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:astravela/features/maps/application/map_controller.dart';
import 'package:astravela/features/maps/data/map_repository.dart';
import 'package:astravela/features/maps/data/saved_place_store.dart';
import 'package:astravela/features/maps/domain/map_models.dart';
import 'package:astravela/features/weather/data/weather_repository.dart';
import 'package:astravela/features/weather/domain/weather_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const monterrey = ObserverLocation(
    id: 'monterrey',
    label: 'Monterrey, Nuevo León, México',
    latitudeDegrees: 25.6866,
    longitudeDegrees: -100.3161,
    elevationMeters: 540,
    ianaTimeZone: 'America/Monterrey',
  );

  test(
    'map selection and layer controls do not make network requests',
    () async {
      final weather = _WeatherRepository();
      final container = _container(weather, monterrey);
      addTearDown(container.dispose);
      final controller = container.read(mapControllerProvider.notifier);
      await controller.load();
      controller.selectPoint(const MapPoint(24.5, -100.5));
      controller.setLightLayerVisible(false);
      controller.setLightLayerOpacity(.4);

      final state = container.read(mapControllerProvider);
      expect(state.selectedLocation, isNull);
      expect(state.selectedCell?.meanRadiance, .09);
      expect(state.lightLayerVisible, isFalse);
      expect(state.lightLayerOpacity, .4);
      expect(weather.calls, 0);
    },
  );

  test('weather and astronomy run only after explicit inspection', () async {
    final weather = _WeatherRepository();
    final container = _container(weather, monterrey);
    addTearDown(container.dispose);
    final controller = container.read(mapControllerProvider.notifier);
    await controller.load();
    expect(weather.calls, 0);
    await controller.inspectSelected();

    final state = container.read(mapControllerProvider);
    expect(weather.calls, 1);
    expect(state.conditions['monterrey']?.hour?.cloudCoverPercent, 22);
    expect(state.astronomy['monterrey'], isNotNull);
  });

  test(
    'saved places compare locally and primary location requires timezone',
    () async {
      final weather = _WeatherRepository();
      final locations = _LocationRepository(monterrey);
      final container = _container(weather, monterrey, locations: locations);
      addTearDown(container.dispose);
      final controller = container.read(mapControllerProvider.notifier);
      await controller.load();
      await controller.saveSelected(name: 'Casa');
      controller.selectPoint(const MapPoint(24.5, -100.5));
      await controller.saveSelected(name: 'Celda remota');
      final places = container.read(mapControllerProvider).savedPlaces;
      expect(places, hasLength(2));

      await controller.toggleComparison(places[0]);
      await controller.toggleComparison(places[1]);
      expect(container.read(mapControllerProvider).compareIds, hasLength(2));
      expect(weather.calls, 0);

      await controller.setPrimary(
        places.firstWhere((place) => place.name == 'Casa'),
      );
      expect(locations.selected?.label, 'Casa');
      await controller.setPrimary(
        places.firstWhere((place) => place.name == 'Celda remota'),
      );
      expect(locations.selected?.label, 'Casa');
    },
  );
}

ProviderContainer _container(
  _WeatherRepository weather,
  ObserverLocation location, {
  _LocationRepository? locations,
}) {
  final memory = MemoryKeyValueStore();
  return ProviderContainer(
    overrides: [
      mapDatasetRepositoryProvider.overrideWithValue(_MapRepository()),
      keyValueStoreProvider.overrideWithValue(memory),
      savedPlaceStoreProvider.overrideWithValue(SavedPlaceStore(memory)),
      locationRepositoryProvider.overrideWithValue(
        locations ?? _LocationRepository(location),
      ),
      weatherRepositoryProvider.overrideWithValue(weather),
      astronomyEngineProvider.overrideWithValue(MeeusAstronomyEngine()),
    ],
  );
}

class _MapRepository implements MapDatasetRepository {
  @override
  Future<MapDataset> load() async => const MapDataset(
    lightGrid: LightGrid(
      year: 2024,
      unit: 'nW/cm2/sr',
      sourceResolutionArcSeconds: 15,
      analysisCellDegrees: 1,
      notice: 'fixture',
      cells: [
        LightCell(
          west: -101,
          south: 24,
          sizeDegrees: 1,
          meanRadiance: .09,
          litShare: .1,
          valuedCells: 57600,
        ),
      ],
    ),
    countries: [],
  );
}

class _LocationRepository implements LocationRepository {
  _LocationRepository(this.location);

  ObserverLocation? location;
  ObserverLocation? selected;

  @override
  Future<void> clear() async => location = null;

  @override
  Future<ObserverLocation?> currentLocation() async => location;

  @override
  Future<List<ObserverLocation>> search(String query) async => [
    if (query.isNotEmpty && location != null) location!,
  ];

  @override
  Future<void> select(ObserverLocation location) async {
    selected = location;
    this.location = location;
  }
}

class _WeatherRepository implements WeatherRepository {
  int calls = 0;

  @override
  Future<WeatherLoadResult> load(
    ObserverLocation location, {
    bool forceRefresh = false,
  }) async {
    calls++;
    final now = DateTime.now().toUtc();
    return WeatherLoadResult(
      forecast: WeatherForecast(
        locationId: location.id,
        hours: [
          WeatherHour(
            atUtc: now,
            temperatureCelsius: 18,
            relativeHumidityPercent: 40,
            cloudCoverPercent: 22,
            cloudCoverLowPercent: 10,
            cloudCoverMidPercent: 8,
            cloudCoverHighPercent: 4,
            windSpeedKph: 12,
            windDirectionDegrees: 80,
            precipitationMillimeters: 0,
            visibilityMeters: 20000,
            dewPointCelsius: 4,
          ),
        ],
        provenance: DataProvenance(
          sourceName: 'fixture',
          sourceUrl: Uri.parse('https://example.invalid'),
          retrievedAt: now,
          kind: DataKind.forecast,
          quality: DataQuality.estimated,
          methodVersion: 'fixture-v1',
        ),
      ),
      freshness: WeatherFreshness.live,
    );
  }
}
