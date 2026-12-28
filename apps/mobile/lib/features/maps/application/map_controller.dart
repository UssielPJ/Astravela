import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../astronomy/domain/astronomy_engine.dart';
import '../../home/application/home_controller.dart';
import '../../location/domain/observer_location.dart';
import '../../weather/domain/weather_models.dart';
import '../data/map_repository.dart';
import '../data/saved_place_store.dart';
import '../domain/map_models.dart';

enum MapLoadStatus { loading, ready, error }

class PlaceConditions {
  const PlaceConditions({required this.result, required this.hour});

  final WeatherLoadResult result;
  final WeatherHour? hour;
}

class PlaceAstronomy {
  const PlaceAstronomy({
    required this.twilight,
    required this.moonRiseSet,
    required this.lunarIllumination,
    required this.planetsAboveHorizon,
  });

  final TwilightTimes twilight;
  final RiseSetTransit moonRiseSet;
  final LunarIllumination lunarIllumination;
  final int planetsAboveHorizon;
}

class MapState {
  const MapState({
    required this.status,
    this.dataset,
    this.selectedPoint,
    this.selectedLabel,
    this.selectedLocation,
    this.savedPlaces = const [],
    this.compareIds = const [],
    this.conditions = const {},
    this.astronomy = const {},
    this.lightLayerVisible = true,
    this.lightLayerOpacity = .72,
    this.message,
  });

  final MapLoadStatus status;
  final MapDataset? dataset;
  final MapPoint? selectedPoint;
  final String? selectedLabel;
  final ObserverLocation? selectedLocation;
  final List<SavedObservationPlace> savedPlaces;
  final List<String> compareIds;
  final Map<String, PlaceConditions> conditions;
  final Map<String, PlaceAstronomy> astronomy;
  final bool lightLayerVisible;
  final double lightLayerOpacity;
  final String? message;

  LightCell? get selectedCell {
    final point = selectedPoint;
    return point == null ? null : dataset?.lightGrid.cellAt(point);
  }

  MapState copyWith({
    MapLoadStatus? status,
    MapDataset? dataset,
    MapPoint? selectedPoint,
    String? selectedLabel,
    ObserverLocation? selectedLocation,
    bool clearSelectedLocation = false,
    List<SavedObservationPlace>? savedPlaces,
    List<String>? compareIds,
    Map<String, PlaceConditions>? conditions,
    Map<String, PlaceAstronomy>? astronomy,
    bool? lightLayerVisible,
    double? lightLayerOpacity,
    String? message,
  }) => MapState(
    status: status ?? this.status,
    dataset: dataset ?? this.dataset,
    selectedPoint: selectedPoint ?? this.selectedPoint,
    selectedLabel: selectedLabel ?? this.selectedLabel,
    selectedLocation: clearSelectedLocation
        ? null
        : selectedLocation ?? this.selectedLocation,
    savedPlaces: savedPlaces ?? this.savedPlaces,
    compareIds: compareIds ?? this.compareIds,
    conditions: conditions ?? this.conditions,
    astronomy: astronomy ?? this.astronomy,
    lightLayerVisible: lightLayerVisible ?? this.lightLayerVisible,
    lightLayerOpacity: lightLayerOpacity ?? this.lightLayerOpacity,
    message: message,
  );
}

final mapDatasetRepositoryProvider = Provider<MapDatasetRepository>(
  (ref) => const AssetMapDatasetRepository(),
);

final savedPlaceStoreProvider = Provider<SavedPlaceStore>(
  (ref) => SavedPlaceStore(ref.watch(keyValueStoreProvider)),
);

final mapControllerProvider = NotifierProvider<MapController, MapState>(
  MapController.new,
);

class MapController extends Notifier<MapState> {
  @override
  MapState build() {
    Future<void>.microtask(load);
    return const MapState(status: MapLoadStatus.loading);
  }

  Future<void> load() async {
    try {
      final values = await Future.wait<Object?>([
        ref.read(mapDatasetRepositoryProvider).load(),
        ref.read(savedPlaceStoreProvider).load(),
        ref.read(locationRepositoryProvider).currentLocation(),
      ]);
      final location = values[2] as ObserverLocation?;
      state = MapState(
        status: MapLoadStatus.ready,
        dataset: values[0] as MapDataset,
        savedPlaces: values[1] as List<SavedObservationPlace>,
        selectedPoint: location == null
            ? const MapPoint(23.6, -102.5)
            : MapPoint(location.latitudeDegrees, location.longitudeDegrees),
        selectedLabel: location?.label ?? 'Centro de México',
        selectedLocation: location,
      );
    } on Exception catch (error) {
      state = MapState(status: MapLoadStatus.error, message: error.toString());
    }
  }

  void selectPoint(MapPoint point) {
    state = state.copyWith(
      selectedPoint: point,
      selectedLabel: 'Punto del mapa',
      clearSelectedLocation: true,
    );
  }

  Future<List<ObserverLocation>> search(String query) =>
      ref.read(locationRepositoryProvider).search(query);

  Future<void> selectLocation(ObserverLocation location) async {
    state = state.copyWith(
      selectedPoint: MapPoint(
        location.latitudeDegrees,
        location.longitudeDegrees,
      ),
      selectedLabel: location.label,
      selectedLocation: location,
    );
  }

  void setLightLayerVisible(bool value) {
    state = state.copyWith(lightLayerVisible: value);
  }

  void setLightLayerOpacity(double value) {
    state = state.copyWith(lightLayerOpacity: value.clamp(0.2, 1));
  }

  void selectSavedPlace(SavedObservationPlace place) {
    state = state.copyWith(
      selectedPoint: place.point,
      selectedLabel: place.name,
      selectedLocation: place.toObserverLocation(),
    );
  }

  Future<void> saveSelected({required String name, String? note}) async {
    final point = state.selectedPoint;
    if (point == null || name.trim().isEmpty) return;
    final location = state.selectedLocation;
    final place = SavedObservationPlace(
      id: '${point.latitude.toStringAsFixed(5)}:${point.longitude.toStringAsFixed(5)}',
      name: name.trim(),
      point: point,
      createdAtUtc: DateTime.now().toUtc(),
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      elevationMeters: location?.elevationMeters,
      ianaTimeZone: location?.ianaTimeZone,
    );
    state = state.copyWith(
      savedPlaces: await ref.read(savedPlaceStoreProvider).save(place),
    );
  }

  Future<void> removePlace(String id) async {
    state = state.copyWith(
      savedPlaces: await ref.read(savedPlaceStoreProvider).remove(id),
      compareIds: state.compareIds.where((value) => value != id).toList(),
    );
  }

  Future<void> toggleComparison(SavedObservationPlace place) async {
    final ids = [...state.compareIds];
    if (ids.remove(place.id)) {
      state = state.copyWith(compareIds: ids);
      return;
    }
    if (ids.length == 3) ids.removeAt(0);
    ids.add(place.id);
    state = state.copyWith(compareIds: ids);
  }

  Future<void> inspectSelected() async {
    final point = state.selectedPoint;
    if (point == null) return;
    final location =
        state.selectedLocation ??
        ObserverLocation(
          id: 'map-${point.latitude}:${point.longitude}',
          label: state.selectedLabel ?? 'Punto del mapa',
          latitudeDegrees: point.latitude,
          longitudeDegrees: point.longitude,
          ianaTimeZone: 'Etc/UTC',
        );
    await _loadConditions(location);
    if (state.selectedLocation != null) await _loadAstronomy(location);
  }

  Future<void> inspectSaved(SavedObservationPlace place) async {
    final location = place.toObserverLocation();
    await _loadConditions(location);
    if (place.ianaTimeZone != null) await _loadAstronomy(location);
  }

  Future<void> setPrimary(SavedObservationPlace place) async {
    if (place.ianaTimeZone == null) return;
    await ref
        .read(locationRepositoryProvider)
        .select(place.toObserverLocation());
    selectSavedPlace(place);
  }

  Future<void> _loadConditions(ObserverLocation location) async {
    try {
      final result = await ref.read(weatherRepositoryProvider).load(location);
      final now = DateTime.now().toUtc();
      WeatherHour? nearest;
      for (final hour in result.forecast.hours) {
        if (nearest == null ||
            hour.atUtc.difference(now).abs() <
                nearest.atUtc.difference(now).abs()) {
          nearest = hour;
        }
      }
      state = state.copyWith(
        conditions: {
          ...state.conditions,
          location.id: PlaceConditions(result: result, hour: nearest),
        },
      );
    } on Exception {
      // Weather remains explicitly unavailable; map and saved places stay usable.
    }
  }

  Future<void> _loadAstronomy(ObserverLocation location) async {
    try {
      final now = DateTime.now().toUtc();
      final engine = ref.read(astronomyEngineProvider);
      final values = await Future.wait<Object>([
        engine.twilight(localDate: now, observer: location),
        engine.riseSet(
          body: SolarSystemBody.moon,
          localDate: now,
          observer: location,
        ),
        engine.lunarIllumination(now),
        Future.wait(
          const [
            SolarSystemBody.mercury,
            SolarSystemBody.venus,
            SolarSystemBody.mars,
            SolarSystemBody.jupiter,
            SolarSystemBody.saturn,
            SolarSystemBody.uranus,
            SolarSystemBody.neptune,
          ].map(
            (body) =>
                engine.position(body: body, atUtc: now, observer: location),
          ),
        ),
      ]);
      final planets = values[3] as List<BodyPosition>;
      state = state.copyWith(
        astronomy: {
          ...state.astronomy,
          location.id: PlaceAstronomy(
            twilight: values[0] as TwilightTimes,
            moonRiseSet: values[1] as RiseSetTransit,
            lunarIllumination: values[2] as LunarIllumination,
            planetsAboveHorizon: planets
                .where((value) => value.isAboveHorizon)
                .length,
          ),
        },
      );
    } on Exception {
      // Unknown stays unknown; no astronomical values are fabricated.
    }
  }
}
