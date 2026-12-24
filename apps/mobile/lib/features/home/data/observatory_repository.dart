import '../domain/observatory_models.dart';
import '../../../core/domain/data_provenance.dart';
import '../../events/domain/astronomical_event.dart';
import '../../location/domain/observer_location.dart';

abstract interface class ObservatoryRepository {
  Future<HomeSnapshot> loadHome();
  Future<AstronomicalEvent?> findEvent(String id);
}

class FakeObservatoryRepository implements ObservatoryRepository {
  FakeObservatoryRepository({this.simulatedDelay = Duration.zero});
  final Duration simulatedDelay;

  static final DataProvenance demoProvenance = DataProvenance(
    sourceName: 'Fixture local Astravela',
    sourceUrl: Uri.parse('https://example.invalid/astravela-demo'),
    retrievedAt: DateTime.utc(2026, 12, 22, 3),
    validUntil: DateTime.utc(2026, 12, 23, 3),
    kind: DataKind.demo,
    quality: DataQuality.estimated,
    methodVersion: 'demo-v1',
  );
  static final AstronomicalEvent demoEvent = AstronomicalEvent(
    id: 'geminidas-demo',
    type: AstronomicalEventType.meteorShower,
    subtype: 'geminids-demo',
    title: 'Géminidas sobre el horizonte',
    description: 'Una escena editorial de demostración para validar la experiencia. No es una predicción ni una tasa observable para esta localidad.',
    celestialBodies: const [],
    startUtc: DateTime.utc(2026, 12, 22, 3),
    maximumUtc: DateTime.utc(2026, 12, 22, 6),
    endUtc: DateTime.utc(2026, 12, 22, 9),
    presentationTimeZone: 'Etc/UTC',
    temporalPrecision: EventTemporalPrecision.interval,
    geographicScope: EventGeographicScope.global,
    localVisibility: EventLocalVisibility.unknown,
    importance: EventImportance.notable,
    status: AstronomicalEventStatus.completed,
    provenance: demoProvenance,
    sourceUpdatedAt: DateTime.utc(2026, 12, 22, 3),
    validUntil: DateTime.utc(2026, 12, 23, 3),
    catalogVersion: 'demo-v1',
    uncertainty: EventUncertainty.unknown,
    localAssessmentNote: 'Condiciones favorables · estimación DEMO',
  );
  static final HomeSnapshot snapshot = HomeSnapshot(
    location: const ObserverLocation(
      id: 'demo-location',
      label: 'Observatorio de demostración',
      latitudeDegrees: 0,
      longitudeDegrees: 0,
      ianaTimeZone: 'Etc/UTC',
    ),
    event: demoEvent,
    hours: const [
      ObservationHour(
        localTimeLabel: '20:00',
        score: 58,
        cloudPercent: 36,
        moonIlluminationPercent: 18,
        darknessPercent: 71,
        summary: 'Parcial',
      ),
      ObservationHour(
        localTimeLabel: '21:00',
        score: 68,
        cloudPercent: 24,
        moonIlluminationPercent: 16,
        darknessPercent: 82,
        summary: 'Mejora',
      ),
      ObservationHour(
        localTimeLabel: '22:00',
        score: 78,
        cloudPercent: 14,
        moonIlluminationPercent: 14,
        darknessPercent: 91,
        summary: 'Recomendada',
      ),
      ObservationHour(
        localTimeLabel: '23:00',
        score: 84,
        cloudPercent: 9,
        moonIlluminationPercent: 12,
        darknessPercent: 96,
        summary: 'Óptima',
      ),
      ObservationHour(
        localTimeLabel: '00:00',
        score: 81,
        cloudPercent: 12,
        moonIlluminationPercent: 10,
        darknessPercent: 98,
        summary: 'Muy buena',
      ),
      ObservationHour(
        localTimeLabel: '01:00',
        score: 73,
        cloudPercent: 21,
        moonIlluminationPercent: 9,
        darknessPercent: 97,
        summary: 'Favorable',
      ),
    ],
    objects: const [
      CelestialObject(
        id: 'jupiter-demo',
        name: 'Júpiter',
        objectClass: 'Planeta · DEMO',
        windowLabel: '22:14–03:40',
        altitudeDegrees: 47,
        directionLabel: 'Este',
      ),
      CelestialObject(
        id: 'orion-demo',
        name: 'Nebulosa de Orión',
        objectClass: 'Nebulosa · DEMO',
        windowLabel: '23:05–04:20',
        altitudeDegrees: 38,
        directionLabel: 'Sureste',
      ),
      CelestialObject(
        id: 'pleiades-demo',
        name: 'Pléyades',
        objectClass: 'Cúmulo · DEMO',
        windowLabel: '21:42–02:55',
        altitudeDegrees: 61,
        directionLabel: 'Noreste',
      ),
    ],
  );

  @override
  Future<HomeSnapshot> loadHome() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    return snapshot;
  }

  @override
  Future<AstronomicalEvent?> findEvent(String id) async =>
      id == demoEvent.id ? demoEvent : null;
}
