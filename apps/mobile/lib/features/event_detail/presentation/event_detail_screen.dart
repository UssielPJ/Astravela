import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/local_time_service.dart';
import '../../events/data/event_repository.dart';
import '../../events/domain/astronomical_event.dart';
import '../../home/application/home_controller.dart';
import '../../notifications/presentation/reminder_sheet.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({required this.eventId, super.key});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Detalle del fenómeno')),
    body: FutureBuilder<AstronomicalEvent?>(
      future: _load(ref),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final event = snapshot.data;
        return event == null
            ? const Center(child: Text('Evento no disponible'))
            : _EventDetails(event: event);
      },
    ),
  );

  Future<AstronomicalEvent?> _load(WidgetRef ref) async {
    var event = await ref
        .read(eventRepositoryProvider)
        .findById(Uri.decodeComponent(eventId));
    if (event == null) return null;
    final observer = await ref
        .read(locationRepositoryProvider)
        .currentLocation();
    if (observer != null) {
      event = await EventLocalizer(ref.read(astronomyEngineProvider))
          .assess(event, observer);
    }
    return event;
  }
}

class _EventDetails extends ConsumerStatefulWidget {
  const _EventDetails({required this.event});
  final AstronomicalEvent event;

  @override
  ConsumerState<_EventDetails> createState() => _EventDetailsState();
}

class _EventDetailsState extends ConsumerState<_EventDetails> {
  var _favorite = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      final favorites = await ref.read(favoriteEventStoreProvider).load();
      if (mounted) {
        setState(() => _favorite = favorites.contains(widget.event.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final local = LocalTimeService().formatDateTime(
      event.maximumUtc,
      event.presentationTimeZone,
    );
    final remaining = event.maximumUtc.difference(DateTime.now().toUtc());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: [
        Chip(
          avatar: const Icon(Icons.calculate_outlined, size: 18),
          label: Text(
            event.isDemo ? 'DATOS DE DEMOSTRACIÓN' : 'CÁLCULO VALIDADO',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _category(event.type),
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(event.title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(event.description),
        const SizedBox(height: 20),
        _DetailCard(
          title: 'TIEMPO Y ALCANCE',
          rows: [
            _DetailRow(
              icon: Icons.schedule,
              label: 'Máximo / instante principal',
              value: '$local · ${event.presentationTimeZone}',
            ),
            _DetailRow(
              icon: Icons.public,
              label: 'Alcance',
              value: event.geographicScope == EventGeographicScope.global
                  ? 'Global'
                  : event.geographicScope.name,
            ),
            _DetailRow(
              icon: Icons.timelapse,
              label: 'Cuenta regresiva',
              value: remaining.isNegative
                  ? 'Evento finalizado'
                  : _durationLabel(remaining),
            ),
            _DetailRow(
              icon: Icons.straighten,
              label: 'Precisión temporal',
              value:
                  '${event.temporalPrecision.name} · incertidumbre ${event.uncertainty.name}',
            ),
          ],
        ),
        const SizedBox(height: 12),
        _DetailCard(
          title: 'DESDE TU UBICACIÓN',
          rows: [
            _DetailRow(
              icon: Icons.visibility_outlined,
              label: 'Visibilidad geométrica',
              value: _visibility(event.localVisibility),
            ),
            _DetailRow(
              icon: Icons.explore_outlined,
              label: 'Azimut / elevación',
              value: event.azimuthDegreesTrueNorth == null
                  ? 'No aplicable o no calculado'
                  : '${event.azimuthDegreesTrueNorth!.toStringAsFixed(1)}° N verdadero · ${event.elevationDegrees!.toStringAsFixed(1)}°',
            ),
            _DetailRow(
              icon: Icons.info_outline,
              label: 'Interpretación',
              value:
                  event.localAssessmentNote ??
                  'Visibilidad local desconocida; no se asume favorable.',
            ),
            const _DetailRow(
              icon: Icons.cloud_outlined,
              label: 'Meteorología',
              value: 'Solo se evalúa dentro del pronóstico cargado de 48 h.',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.source_outlined),
            title: Text(event.provenance.sourceName),
            subtitle: Text(
              '${event.provenance.kind.name} · ${event.provenance.methodVersion}\n${event.provenance.sourceUrl}',
            ),
            isThreeLine: true,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () async {
            final values = await ref
                .read(favoriteEventStoreProvider)
                .toggle(event.id);
            if (mounted) {
              setState(() => _favorite = values.contains(event.id));
            }
          },
          icon: Icon(_favorite ? Icons.star : Icons.star_border),
          label: Text(_favorite ? 'Guardado en favoritos' : 'Guardar favorito'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _skyObjectId(event) == null
              ? null
              : () => context.push(
                  Uri(
                    path: '/cielo',
                    queryParameters: {
                      'object': _skyObjectId(event),
                      'at': event.maximumUtc.toUtc().toIso8601String(),
                    },
                  ).toString(),
                ),
          icon: const Icon(Icons.blur_circular),
          label: Text(
            _skyObjectId(event) == null
                ? 'Posición celeste no disponible para este tipo'
                : 'Localizar en el cielo al máximo',
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => showReminderSheet(context, ref, event),
          icon: const Icon(Icons.add_alert_outlined),
          label: const Text('Crear o modificar recordatorio'),
        ),
      ],
    );
  }

  String? _skyObjectId(AstronomicalEvent event) {
    if (event.type == AstronomicalEventType.lunarPhase) return 'body:moon';
    if (event.type == AstronomicalEventType.season) return 'body:sun';
    const bodies = {
      'Mercury': 'body:mercury',
      'Venus': 'body:venus',
      'Mars': 'body:mars',
      'Jupiter': 'body:jupiter',
      'Saturn': 'body:saturn',
      'Uranus': 'body:uranus',
      'Neptune': 'body:neptune',
      'Moon': 'body:moon',
      'Sun': 'body:sun',
    };
    for (final body in event.celestialBodies) {
      if (bodies[body] case final id?) return id;
    }
    return null;
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(value),
            ],
          ),
        ),
      ],
    ),
  );
}

String _category(AstronomicalEventType type) => switch (type) {
  AstronomicalEventType.lunarPhase => 'FASE LUNAR',
  AstronomicalEventType.season => 'ESTACIÓN ASTRONÓMICA',
  _ => type.name.toUpperCase(),
};

String _visibility(EventLocalVisibility value) => switch (value) {
  EventLocalVisibility.global => 'Evento global',
  EventLocalVisibility.potentiallyVisible => 'Potencialmente visible',
  EventLocalVisibility.notGeometricallyVisible => 'No visible geométricamente',
  EventLocalVisibility.unknown => 'Desconocida',
};

String _durationLabel(Duration duration) {
  final days = duration.inDays;
  final hours = duration.inHours.remainder(24);
  return days > 0 ? '$days días · $hours h' : '${duration.inHours} h';
}
