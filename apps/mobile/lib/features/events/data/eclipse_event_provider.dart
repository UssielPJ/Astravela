import '../../../core/domain/data_provenance.dart';
import '../domain/astronomical_event.dart';
import 'event_repository.dart';

/// NASA GSFC global eclipse catalogue extract. It is deliberately global:
/// no local contacts or visibility are inferred from approximate positions.
class NasaGlobalEclipseProvider implements AstronomicalEventProvider {
  const NasaGlobalEclipseProvider({this.now});

  final DateTime Function()? now;

  @override
  String get providerId => 'nasa-eclipse-catalog-global-2026-2027-v1';

  @override
  Future<EventProviderResult> eventsBetween(
    DateTime startUtc,
    DateTime endUtc,
  ) async {
    final retrieved = (now?.call() ?? DateTime.now()).toUtc();
    final events = _catalog
        .map((entry) => _event(entry, retrieved))
        .where(
          (event) =>
              !event.maximumUtc.isBefore(startUtc.toUtc()) &&
              event.maximumUtc.isBefore(endUtc.toUtc()),
        )
        .toList(growable: false);
    return EventProviderResult(
      events: events,
      providerId: providerId,
      retrievedAt: retrieved,
    );
  }

  AstronomicalEvent _event(
    _EclipseEntry entry,
    DateTime retrieved,
  ) => AstronomicalEvent(
    id: 'nasa:eclipse:${entry.kind.name}:${entry.atUtc.toIso8601String()}',
    type: AstronomicalEventType.eclipse,
    subtype: entry.kind.name,
    title: entry.title,
    description:
        '${entry.title}. Referencia global del catálogo NASA GSFC; '
        'las circunstancias locales no están validadas por Astravela.',
    celestialBodies: entry.kind == EclipseKind.solar
        ? const ['Sun', 'Moon', 'Earth']
        : const ['Moon', 'Earth', 'Sun'],
    maximumUtc: entry.atUtc,
    presentationTimeZone: 'Etc/UTC',
    temporalPrecision: EventTemporalPrecision.minute,
    geographicScope: EventGeographicScope.global,
    localVisibility: EventLocalVisibility.unknown,
    importance: EventImportance.major,
    status: entry.atUtc.isBefore(retrieved)
        ? AstronomicalEventStatus.completed
        : AstronomicalEventStatus.scheduled,
    provenance: DataProvenance(
      sourceName: 'NASA GSFC Eclipse Web Site',
      sourceUrl: Uri.parse('https://eclipse.gsfc.nasa.gov/eclipse.html'),
      retrievedAt: retrieved,
      validUntil: DateTime.utc(2028),
      kind: DataKind.editorial,
      quality: DataQuality.verified,
      methodVersion: 'nasa-global-eclipse-catalog-v1',
    ),
    sourceUpdatedAt: retrieved,
    validUntil: DateTime.utc(2028),
    catalogVersion: 'NASA GSFC 2026-2027 global list',
    uncertainty: EventUncertainty.low,
    details: EclipseEventDetails(
      kind: entry.kind,
      catalogYear: entry.atUtc.year,
    ),
    localAssessmentNote:
        'Visibilidad local no disponible: se requiere un método '
        'de circunstancias de eclipse específico. Nunca uses este evento para '
        'retirar protección solar.',
  );

  static final _catalog = <_EclipseEntry>[
    _EclipseEntry(
      'Eclipse solar anular',
      EclipseKind.solar,
      DateTime.utc(2026, 2, 17),
    ),
    _EclipseEntry(
      'Eclipse lunar total',
      EclipseKind.lunar,
      DateTime.utc(2026, 3, 3),
    ),
    _EclipseEntry(
      'Eclipse solar total',
      EclipseKind.solar,
      DateTime.utc(2026, 8, 12),
    ),
    _EclipseEntry(
      'Eclipse lunar parcial',
      EclipseKind.lunar,
      DateTime.utc(2026, 8, 28),
    ),
    _EclipseEntry(
      'Eclipse solar anular',
      EclipseKind.solar,
      DateTime.utc(2027, 2, 6),
    ),
    _EclipseEntry(
      'Eclipse lunar penumbral',
      EclipseKind.lunar,
      DateTime.utc(2027, 2, 20),
    ),
    _EclipseEntry(
      'Eclipse lunar penumbral',
      EclipseKind.lunar,
      DateTime.utc(2027, 7, 18),
    ),
    _EclipseEntry(
      'Eclipse solar total',
      EclipseKind.solar,
      DateTime.utc(2027, 8, 2),
    ),
    _EclipseEntry(
      'Eclipse lunar penumbral',
      EclipseKind.lunar,
      DateTime.utc(2027, 8, 17),
    ),
  ];
}

class _EclipseEntry {
  const _EclipseEntry(this.title, this.kind, this.atUtc);
  final String title;
  final EclipseKind kind;
  final DateTime atUtc;
}
