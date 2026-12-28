import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../astronomy/domain/astronomy_engine.dart';
import '../../home/application/home_controller.dart';
import '../../location/domain/observer_location.dart';
import '../data/star_catalog_repository.dart';
import '../domain/sky_projection.dart';
import '../domain/star_catalog.dart';
import '../domain/stellar_position_engine.dart';

enum SkyMapStatus { loading, ready, noLocation, error }

enum SkyObjectKind { star, sun, moon, planet }

class SkyObjectSnapshot {
  const SkyObjectSnapshot({
    required this.id,
    required this.name,
    required this.kind,
    required this.azimuthDegrees,
    required this.elevationDegrees,
    required this.rightAscensionDegrees,
    required this.declinationDegrees,
    required this.coordinateFrame,
    required this.source,
    this.visualMagnitude,
    this.distanceLabel,
    this.star,
    this.body,
  });

  final String id;
  final String name;
  final SkyObjectKind kind;
  final double azimuthDegrees;
  final double elevationDegrees;
  final double rightAscensionDegrees;
  final double declinationDegrees;
  final String coordinateFrame;
  final String source;
  final double? visualMagnitude;
  final String? distanceLabel;
  final StarCatalogEntry? star;
  final SolarSystemBody? body;

  bool get isAboveHorizon => elevationDegrees >= 0;
}

class SkyCurve {
  const SkyCurve({required this.id, required this.points});
  final String id;
  final List<SkyDirection> points;
}

class SkyLayers {
  const SkyLayers({
    this.horizon = true,
    this.horizontalGrid = true,
    this.equatorialGrid = false,
    this.ecliptic = true,
    this.constellationLines = true,
    this.constellationNames = true,
    this.showBelowHorizon = false,
  });

  final bool horizon;
  final bool horizontalGrid;
  final bool equatorialGrid;
  final bool ecliptic;
  final bool constellationLines;
  final bool constellationNames;
  final bool showBelowHorizon;

  SkyLayers copyWith({
    bool? horizon,
    bool? horizontalGrid,
    bool? equatorialGrid,
    bool? ecliptic,
    bool? constellationLines,
    bool? constellationNames,
    bool? showBelowHorizon,
  }) => SkyLayers(
    horizon: horizon ?? this.horizon,
    horizontalGrid: horizontalGrid ?? this.horizontalGrid,
    equatorialGrid: equatorialGrid ?? this.equatorialGrid,
    ecliptic: ecliptic ?? this.ecliptic,
    constellationLines: constellationLines ?? this.constellationLines,
    constellationNames: constellationNames ?? this.constellationNames,
    showBelowHorizon: showBelowHorizon ?? this.showBelowHorizon,
  );
}

class SkyMapState {
  const SkyMapState({
    required this.status,
    required this.atUtc,
    this.location,
    this.catalog,
    this.objects = const [],
    this.equatorialGrid = const [],
    this.ecliptic = const [],
    this.camera = const SkyCamera(),
    this.layers = const SkyLayers(),
    this.magnitudeLimit = 4,
    this.selectedId,
    this.isPlaying = false,
    this.playbackMinutesPerSecond = 10,
    this.message,
    this.calculationMilliseconds,
  });

  final SkyMapStatus status;
  final DateTime atUtc;
  final ObserverLocation? location;
  final StarCatalog? catalog;
  final List<SkyObjectSnapshot> objects;
  final List<SkyCurve> equatorialGrid;
  final List<SkyDirection> ecliptic;
  final SkyCamera camera;
  final SkyLayers layers;
  final double magnitudeLimit;
  final String? selectedId;
  final bool isPlaying;
  final int playbackMinutesPerSecond;
  final String? message;
  final int? calculationMilliseconds;

  SkyObjectSnapshot? get selected => selectedId == null
      ? null
      : objects.where((value) => value.id == selectedId).firstOrNull;

  SkyMapState copyWith({
    SkyMapStatus? status,
    DateTime? atUtc,
    ObserverLocation? location,
    StarCatalog? catalog,
    List<SkyObjectSnapshot>? objects,
    List<SkyCurve>? equatorialGrid,
    List<SkyDirection>? ecliptic,
    SkyCamera? camera,
    SkyLayers? layers,
    double? magnitudeLimit,
    String? selectedId,
    bool clearSelection = false,
    bool? isPlaying,
    int? playbackMinutesPerSecond,
    String? message,
    int? calculationMilliseconds,
  }) => SkyMapState(
    status: status ?? this.status,
    atUtc: atUtc ?? this.atUtc,
    location: location ?? this.location,
    catalog: catalog ?? this.catalog,
    objects: objects ?? this.objects,
    equatorialGrid: equatorialGrid ?? this.equatorialGrid,
    ecliptic: ecliptic ?? this.ecliptic,
    camera: camera ?? this.camera,
    layers: layers ?? this.layers,
    magnitudeLimit: magnitudeLimit ?? this.magnitudeLimit,
    selectedId: clearSelection ? null : selectedId ?? this.selectedId,
    isPlaying: isPlaying ?? this.isPlaying,
    playbackMinutesPerSecond:
        playbackMinutesPerSecond ?? this.playbackMinutesPerSecond,
    message: message,
    calculationMilliseconds:
        calculationMilliseconds ?? this.calculationMilliseconds,
  );
}

final starCatalogRepositoryProvider = Provider<StarCatalogRepository>(
  (ref) => AssetStarCatalogRepository(),
);

final stellarPositionEngineProvider = Provider<StellarPositionEngine>(
  (ref) => const StellarPositionEngine(),
);

final skyMapControllerProvider =
    NotifierProvider<SkyMapController, SkyMapState>(SkyMapController.new);

class SkyMapController extends Notifier<SkyMapState> {
  Timer? _playTimer;
  int _generation = 0;

  @override
  SkyMapState build() {
    ref.onDispose(() => _playTimer?.cancel());
    Future<void>.microtask(load);
    return SkyMapState(
      status: SkyMapStatus.loading,
      atUtc: DateTime.now().toUtc(),
    );
  }

  Future<void> load() async {
    state = state.copyWith(status: SkyMapStatus.loading);
    try {
      final results = await Future.wait([
        ref.read(starCatalogRepositoryProvider).load(),
        ref.read(locationRepositoryProvider).currentLocation(),
      ]);
      final catalog = results[0] as StarCatalog;
      final location = results[1] as ObserverLocation?;
      if (location == null) {
        state = state.copyWith(
          status: SkyMapStatus.noLocation,
          catalog: catalog,
          message: 'Selecciona una localidad manual para calcular el cielo.',
        );
        return;
      }
      state = state.copyWith(
        status: SkyMapStatus.ready,
        catalog: catalog,
        location: location,
      );
      await _calculate();
    } on Exception catch (error) {
      state = state.copyWith(status: SkyMapStatus.error, message: '$error');
    }
  }

  Future<void> setObserverLocation(ObserverLocation location) async {
    state = state.copyWith(
      status: SkyMapStatus.ready,
      location: location,
      message: null,
    );
    await _calculate();
  }

  Future<void> _calculate() async {
    final catalog = state.catalog;
    final location = state.location;
    if (catalog == null || location == null) return;
    final generation = ++_generation;
    final stopwatch = Stopwatch()..start();
    final stellarEngine = ref.read(stellarPositionEngineProvider);
    final stars = <SkyObjectSnapshot>[];
    for (final star in catalog.entries) {
      final position = stellarEngine.position(
        star: star,
        atUtc: state.atUtc,
        observer: location,
      );
      stars.add(
        SkyObjectSnapshot(
          id: star.id,
          name: star.displayName,
          kind: SkyObjectKind.star,
          azimuthDegrees: position.horizontal.azimuthDegreesTrueNorth,
          elevationDegrees: position.horizontal.elevationDegrees,
          rightAscensionDegrees:
              position.meanCoordinatesOfDate.rightAscensionDegrees,
          declinationDegrees: position.meanCoordinatesOfDate.declinationDegrees,
          coordinateFrame: position.meanCoordinatesOfDate.frame,
          visualMagnitude: star.visualMagnitude,
          distanceLabel: star.distanceParsecs == null
              ? null
              : '${star.distanceParsecs!.toStringAsFixed(1)} pc (paralaje de catálogo)',
          source: star.source,
          star: star,
        ),
      );
    }
    final astronomy = ref.read(astronomyEngineProvider);
    final bodies = await Future.wait(
      SolarSystemBody.values.map(
        (body) => astronomy.position(
          body: body,
          atUtc: state.atUtc,
          observer: location,
        ),
      ),
    );
    final equatorialGrid = _equatorialGrid(stellarEngine, location);
    final ecliptic = _ecliptic(stellarEngine, location);
    if (generation != _generation) return;
    final objects = <SkyObjectSnapshot>[...stars, ...bodies.map(_bodySnapshot)];
    stopwatch.stop();
    state = state.copyWith(
      status: SkyMapStatus.ready,
      objects: List.unmodifiable(objects),
      equatorialGrid: equatorialGrid,
      ecliptic: ecliptic,
      calculationMilliseconds: stopwatch.elapsedMilliseconds,
    );
  }

  List<SkyCurve> _equatorialGrid(
    StellarPositionEngine engine,
    ObserverLocation location,
  ) {
    final curves = <SkyCurve>[];
    for (final dec in const [-60.0, -30.0, 0.0, 30.0, 60.0]) {
      curves.add(
        SkyCurve(
          id: 'dec:$dec',
          points: [
            for (var ra = 0.0; ra <= 360; ra += 5)
              _direction(engine, location, ra, dec),
          ],
        ),
      );
    }
    for (var ra = 0.0; ra < 360; ra += 30) {
      curves.add(
        SkyCurve(
          id: 'ra:$ra',
          points: [
            for (var dec = -85.0; dec <= 85; dec += 5)
              _direction(engine, location, ra, dec),
          ],
        ),
      );
    }
    return List.unmodifiable(curves);
  }

  List<SkyDirection> _ecliptic(
    StellarPositionEngine engine,
    ObserverLocation location,
  ) {
    final julianDate =
        state.atUtc.millisecondsSinceEpoch / 86400000 + 2440587.5;
    final centuries = (julianDate - 2451545.0) / 36525;
    final obliquity =
        23.4392911111 -
        0.0130041667 * centuries -
        0.0000001639 * centuries * centuries +
        0.0000005036 * centuries * centuries * centuries;
    final epsilon = obliquity * math.pi / 180;
    return List.unmodifiable([
      for (var longitude = 0.0; longitude <= 360; longitude += 3)
        () {
          final lambda = longitude * math.pi / 180;
          final ra =
              math.atan2(
                math.sin(lambda) * math.cos(epsilon),
                math.cos(lambda),
              ) *
              180 /
              math.pi;
          final dec =
              math.asin(math.sin(epsilon) * math.sin(lambda)) * 180 / math.pi;
          return _direction(engine, location, ra, dec);
        }(),
    ]);
  }

  SkyDirection _direction(
    StellarPositionEngine engine,
    ObserverLocation location,
    double ra,
    double dec,
  ) {
    final horizontal = engine.horizontalFromMeanEquatorial(
      rightAscensionDegrees: ra,
      declinationDegrees: dec,
      atUtc: state.atUtc,
      observer: location,
    );
    return SkyDirection(
      azimuthDegrees: horizontal.azimuthDegreesTrueNorth,
      elevationDegrees: horizontal.elevationDegrees,
    );
  }

  SkyObjectSnapshot _bodySnapshot(BodyPosition value) {
    final isSun = value.body == SolarSystemBody.sun;
    final isMoon = value.body == SolarSystemBody.moon;
    return SkyObjectSnapshot(
      id: 'body:${value.body.name}',
      name: _bodyName(value.body),
      kind: isSun
          ? SkyObjectKind.sun
          : isMoon
          ? SkyObjectKind.moon
          : SkyObjectKind.planet,
      azimuthDegrees: value.horizontal.azimuthDegreesTrueNorth,
      elevationDegrees: value.horizontal.elevationDegrees,
      rightAscensionDegrees: value.equatorial.rightAscensionDegrees,
      declinationDegrees: value.equatorial.declinationDegrees,
      coordinateFrame: value.equatorial.frame,
      distanceLabel: '${value.distanceAstronomicalUnits.toStringAsFixed(4)} au',
      source: value.provenance.sourceName,
      body: value.body,
    );
  }

  void pan(double deltaAzimuth, double deltaElevation) {
    state = state.copyWith(
      camera: state.camera.copyWith(
        azimuthDegrees: state.camera.azimuthDegrees + deltaAzimuth,
        elevationDegrees: state.camera.elevationDegrees + deltaElevation,
      ),
    );
  }

  void zoom(double scale) {
    if (!scale.isFinite || scale <= 0) return;
    state = state.copyWith(
      camera: state.camera.copyWith(
        fieldOfViewDegrees: state.camera.fieldOfViewDegrees / scale,
      ),
    );
  }

  void resetCamera() => state = state.copyWith(camera: const SkyCamera());

  void orientTo(double azimuthDegrees) => state = state.copyWith(
    camera: state.camera.copyWith(azimuthDegrees: azimuthDegrees),
  );

  void orientCamera(
    double azimuthDegrees,
    double elevationDegrees, {
    double rollDegrees = 0,
  }) => state = state.copyWith(
    camera: state.camera.copyWith(
      azimuthDegrees: azimuthDegrees,
      elevationDegrees: elevationDegrees,
      rollDegrees: rollDegrees,
    ),
  );

  void select(String? id, {bool center = true}) {
    final selected = id == null
        ? null
        : state.objects.where((object) => object.id == id).firstOrNull;
    state = state.copyWith(
      selectedId: id,
      clearSelection: id == null,
      camera: center && selected != null
          ? state.camera.copyWith(
              azimuthDegrees: selected.azimuthDegrees,
              elevationDegrees: selected.elevationDegrees,
            )
          : state.camera,
    );
  }

  List<SkyObjectSnapshot> search(String query) {
    final normalized = query.trim().toLowerCase();
    return state.objects
        .where((object) {
          return object.name.toLowerCase().contains(normalized) ||
              object.id.toLowerCase().contains(normalized) ||
              (object.star?.designation?.toLowerCase().contains(normalized) ??
                  false);
        })
        .take(40)
        .toList(growable: false);
  }

  void setLayers(SkyLayers value) => state = state.copyWith(layers: value);

  void setMagnitudeLimit(double value) =>
      state = state.copyWith(magnitudeLimit: value.clamp(-1.5, 4));

  Future<void> setTime(DateTime utc) async {
    state = state.copyWith(atUtc: utc.toUtc());
    await _calculate();
  }

  Future<void> step(Duration duration) => setTime(state.atUtc.add(duration));

  Future<void> now() => setTime(DateTime.now().toUtc());

  void setPlaybackSpeed(int minutesPerSecond) => state = state.copyWith(
    playbackMinutesPerSecond: minutesPerSecond.clamp(1, 1440),
  );

  void togglePlayback() {
    final play = !state.isPlaying;
    _playTimer?.cancel();
    state = state.copyWith(isPlaying: play);
    if (play) {
      _playTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        setTime(
          state.atUtc.add(Duration(minutes: state.playbackMinutesPerSecond)),
        );
      });
    }
  }
}

String _bodyName(SolarSystemBody body) => switch (body) {
  SolarSystemBody.sun => 'Sol',
  SolarSystemBody.moon => 'Luna',
  SolarSystemBody.mercury => 'Mercurio',
  SolarSystemBody.venus => 'Venus',
  SolarSystemBody.mars => 'Marte',
  SolarSystemBody.jupiter => 'Júpiter',
  SolarSystemBody.saturn => 'Saturno',
  SolarSystemBody.uranus => 'Urano',
  SolarSystemBody.neptune => 'Neptuno',
};
