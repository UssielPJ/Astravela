import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/local_time_service.dart';
import '../../../design_system/app_theme.dart';
import '../application/events_controller.dart';
import '../domain/astronomical_event.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  var _calendarView = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventsControllerProvider);
    final controller = ref.read(eventsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario astronómico'),
        actions: [
          IconButton(
            tooltip: _calendarView ? 'Mostrar lista' : 'Mostrar calendario',
            onPressed: () => setState(() => _calendarView = !_calendarView),
            icon: Icon(
              _calendarView ? Icons.view_agenda_outlined : Icons.calendar_month,
            ),
          ),
        ],
      ),
      body: switch (state.status) {
        EventsStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        EventsStatus.error => _MessageState(
          icon: Icons.cloud_off_outlined,
          title: 'Calendario no disponible',
          message: state.message ?? 'Error recuperable.',
          action: () => controller.load(forceRefresh: true),
        ),
        EventsStatus.empty => _MessageState(
          icon: Icons.event_busy_outlined,
          title: 'Sin eventos verificados',
          message: 'No se inventaron eventos para completar el calendario.',
          action: () => controller.load(forceRefresh: true),
        ),
        EventsStatus.ready => RefreshIndicator(
          onRefresh: () => controller.load(forceRefresh: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              if (state.isStale || state.providerErrors.isNotEmpty)
                _StatusBanner(state: state),
              SearchBar(
                hintText: 'Buscar fase, equinoccio o solsticio',
                leading: const Icon(Icons.search),
                onChanged: controller.setSearch,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    FilterChip(
                      label: const Text('Todos'),
                      selected: state.typeFilter == null,
                      onSelected: (_) => controller.setType(null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Fases lunares'),
                      selected:
                          state.typeFilter == AstronomicalEventType.lunarPhase,
                      onSelected: (_) =>
                          controller.setType(AstronomicalEventType.lunarPhase),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Estaciones'),
                      selected:
                          state.typeFilter == AstronomicalEventType.season,
                      onSelected: (_) =>
                          controller.setType(AstronomicalEventType.season),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Relevancia local'),
                      selected: state.localOnly,
                      onSelected: controller.setLocalOnly,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_calendarView)
                _MonthCalendar(
                  month: state.selectedMonth ?? DateTime.now(),
                  events: state.filteredEvents,
                  onMonthChanged: controller.setMonth,
                  onEventTap: _openEvent,
                )
              else
                _EventGroups(
                  events: state.filteredEvents,
                  favorites: state.favorites,
                  onFavorite: controller.toggleFavorite,
                  onOpen: _openEvent,
                ),
            ],
          ),
        ),
      },
    );
  }

  void _openEvent(AstronomicalEvent event) =>
      context.push('/evento/${Uri.encodeComponent(event.id)}');
}

class _EventGroups extends StatelessWidget {
  const _EventGroups({
    required this.events,
    required this.favorites,
    required this.onFavorite,
    required this.onOpen,
  });

  final List<AstronomicalEvent> events;
  final Set<String> favorites;
  final ValueChanged<String> onFavorite;
  final ValueChanged<AstronomicalEvent> onOpen;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: Text('Ningún evento coincide con los filtros.')),
      );
    }
    final now = DateTime.now().toUtc();
    final todayEnd = DateTime.utc(now.year, now.month, now.day + 1);
    final weekEnd = todayEnd.add(const Duration(days: 7));
    final groups = <String, List<AstronomicalEvent>>{
      'HOY': events.where((e) => e.maximumUtc.isBefore(todayEnd)).toList(),
      'ESTA SEMANA': events
          .where(
            (e) =>
                !e.maximumUtc.isBefore(todayEnd) &&
                e.maximumUtc.isBefore(weekEnd),
          )
          .toList(),
      'PRÓXIMOS MESES': events
          .where((e) => !e.maximumUtc.isBefore(weekEnd))
          .toList(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in groups.entries)
          if (entry.value.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 8),
              child: Text(
                entry.key,
                style: const TextStyle(
                  color: AstroColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            for (final event in entry.value)
              _EventCard(
                event: event,
                favorite: favorites.contains(event.id),
                onFavorite: () => onFavorite(event.id),
                onOpen: () => onOpen(event),
              ),
          ],
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.favorite,
    required this.onFavorite,
    required this.onOpen,
  });

  final AstronomicalEvent event;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final localTime = LocalTimeService().formatDateTime(
      event.maximumUtc,
      event.presentationTimeZone,
    );
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _eventColor(event).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_eventIcon(event), color: _eventColor(event)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(localTime),
                    const SizedBox(height: 4),
                    Text(
                      _visibilityLabel(event.localVisibility),
                      style: TextStyle(color: _eventColor(event), fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: favorite ? 'Quitar de favoritos' : 'Guardar favorito',
                onPressed: onFavorite,
                icon: Icon(favorite ? Icons.star : Icons.star_border),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.events,
    required this.onMonthChanged,
    required this.onEventTap,
  });

  final DateTime month;
  final List<AstronomicalEvent> events;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<AstronomicalEvent> onEventTap;

  @override
  Widget build(BuildContext context) {
    final days = DateTime.utc(month.year, month.month + 1, 0).day;
    final offset = DateTime.utc(month.year, month.month).weekday - 1;
    final cells = offset + days;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mes anterior',
                  onPressed: () =>
                      onMonthChanged(DateTime.utc(month.year, month.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '${_monthName(month.month)} ${month.year}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Mes siguiente',
                  onPressed: () =>
                      onMonthChanged(DateTime.utc(month.year, month.month + 1)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              children: [
                for (final day in ['L', 'M', 'X', 'J', 'V', 'S', 'D'])
                  Expanded(child: Center(child: Text(day))),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: ((cells + 6) ~/ 7) * 7,
              itemBuilder: (context, index) {
                final day = index - offset + 1;
                if (day < 1 || day > days) return const SizedBox.shrink();
                final dayEvents = events
                    .where((event) {
                      final at = LocalTimeService().atLocation(
                        event.maximumUtc,
                        event.presentationTimeZone,
                      );
                      return at.year == month.year &&
                          at.month == month.month &&
                          at.day == day;
                    })
                    .toList(growable: false);
                return Semantics(
                  label: '$day, ${dayEvents.length} eventos',
                  button: dayEvents.isNotEmpty,
                  child: InkWell(
                    onTap: dayEvents.isEmpty
                        ? null
                        : () => onEventTap(dayEvents.first),
                    borderRadius: BorderRadius.circular(10),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: dayEvents.isEmpty
                            ? Colors.transparent
                            : AstroColors.navigation.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: dayEvents.isEmpty
                            ? null
                            : Border.all(color: AstroColors.navigation),
                      ),
                      child: Center(child: Text('$day')),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Toca un día marcado para abrir su primer evento. Las horas se muestran en la zona seleccionada en el detalle.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.state});
  final EventsState state;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.info_outline),
      title: Text(
        state.isStale ? 'Calendario guardado' : 'Actualización parcial',
      ),
      subtitle: Text(
        state.isStale ? 'Se conservan datos válidos sin conexión.' : 'Un proveedor no respondió; los demás eventos siguen disponibles.',
      ),
    ),
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
  });
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: action, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}

Color _eventColor(AstronomicalEvent event) => switch (event.type) {
  AstronomicalEventType.lunarPhase => AstroColors.celestial,
  AstronomicalEventType.season => AstroColors.solar,
  _ => AstroColors.deepSpace,
};

IconData _eventIcon(AstronomicalEvent event) => switch (event.type) {
  AstronomicalEventType.lunarPhase => Icons.brightness_2_outlined,
  AstronomicalEventType.season => Icons.wb_sunny_outlined,
  _ => Icons.auto_awesome_outlined,
};

String _visibilityLabel(EventLocalVisibility value) => switch (value) {
  EventLocalVisibility.global => 'Evento global',
  EventLocalVisibility.potentiallyVisible => 'Potencialmente visible',
  EventLocalVisibility.notGeometricallyVisible => 'No visible geométricamente',
  EventLocalVisibility.unknown => 'Visibilidad local desconocida',
};

String _monthName(int month) => const [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
][month - 1];
