import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/local_time_service.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/instrument_components.dart';
import '../../notifications/application/notification_controller.dart';
import '../../notifications/domain/notification_models.dart';
import '../../notifications/domain/notification_services.dart';
import '../../notifications/presentation/reminder_sheet.dart';
import '../application/events_controller.dart';
import '../domain/astronomical_event.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventsControllerProvider);
    final controller = ref.read(eventsControllerProvider.notifier);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (state.status) {
          EventsStatus.loading => const _LoadingAgenda(),
          EventsStatus.error => _AgendaMessage(
            title: 'Calendario no disponible',
            message: state.message ?? 'Error recuperable.',
            action: () => controller.load(forceRefresh: true),
          ),
          EventsStatus.empty => _AgendaMessage(
            title: 'Sin eventos verificados',
            message: 'No se inventaron eventos para completar la agenda.',
            action: () => controller.load(forceRefresh: true),
          ),
          EventsStatus.ready => _AgendaReady(state: state),
        },
      ),
    );
  }
}

class _AgendaReady extends ConsumerWidget {
  const _AgendaReady({required this.state});

  final EventsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(eventsControllerProvider.notifier);
    final month = state.selectedMonth ?? _monthOfFirst(state.events);
    final months = List.generate(
      4,
      (index) => DateTime.utc(month.year, month.month + index - 1),
    );
    final events = state.filteredEvents
        .where((event) {
          final local = LocalTimeService().atLocation(
            event.maximumUtc,
            event.presentationTimeZone,
          );
          return local.year == month.year && local.month == month.month;
        })
        .toList(growable: false);
    return RefreshIndicator(
      onRefresh: () => controller.load(forceRefresh: true),
      child: CustomScrollView(
        key: const Key('agenda-scroll'),
        slivers: [
          SliverToBoxAdapter(
            child: InstrumentHeader(
              label: 'Efemérides y tránsitos',
              title: 'Calendario Celeste',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.events.firstOrNull?.presentationTimeZone ?? 'IANA',
                    style: monoStyle(
                      context,
                      size: 11,
                      color: AstravelaTokens.of(context).brass,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Centro de alertas',
                    onPressed: () => context.push('/alertas'),
                    icon: const Icon(Icons.notifications_outlined),
                  ),
                ],
              ),
            ),
          ),
          if (state.isStale || state.providerErrors.isNotEmpty)
            SliverToBoxAdapter(
              child: AvailabilityBand(
                title: state.isStale
                    ? 'Calendario guardado'
                    : 'Actualización parcial',
                message: state.isStale
                    ? 'Se conservan datos locales válidos sin conexión.'
                    : 'Un proveedor no respondió; los demás eventos siguen disponibles.',
              ),
            ),
          SliverToBoxAdapter(
            child: _MonthStrip(
              months: months,
              selected: month,
              onSelected: controller.setMonth,
            ),
          ),
          SliverToBoxAdapter(
            child: ExpansionTile(
              key: const Key('agenda-filters'),
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              title: const Text('Búsqueda y filtros'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar fase, equinoccio o solsticio',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: controller.setSearch,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Todos'),
                      selected: state.typeFilter == null,
                      onSelected: (_) => controller.setType(null),
                    ),
                    FilterChip(
                      label: const Text('Fases lunares'),
                      selected:
                          state.typeFilter == AstronomicalEventType.lunarPhase,
                      onSelected: (_) =>
                          controller.setType(AstronomicalEventType.lunarPhase),
                    ),
                    FilterChip(
                      label: const Text('Estaciones'),
                      selected:
                          state.typeFilter == AstronomicalEventType.season,
                      onSelected: (_) =>
                          controller.setType(AstronomicalEventType.season),
                    ),
                    FilterChip(
                      label: const Text('Relevancia local'),
                      selected: state.localOnly,
                      onSelected: controller.setLocalOnly,
                    ),
                  ],
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: InstrumentSectionHeader(
              title: 'Cronología · ${_monthName(month.month)} ${month.year}',
              trailing: Text(
                '${events.length} EVENTOS',
                style: monoStyle(context, size: 12),
              ),
            ),
          ),
          if (events.isEmpty)
            const SliverToBoxAdapter(
              child: AvailabilityBand(
                title: 'Sin eventos en este período',
                message: 'Explora otro mes o cambia los filtros. Los datos ausentes no se sustituyen por fixtures.',
                icon: Icons.event_busy_outlined,
              ),
            )
          else
            SliverList.builder(
              itemCount: events.length,
              itemBuilder: (context, index) => _TimelineRow(
                event: events[index],
                favorite: state.favorites.contains(events[index].id),
                selected: index == 0,
                onFavorite: () => controller.toggleFavorite(events[index].id),
                onOpen: () => context.push(
                  '/evento/${Uri.encodeComponent(events[index].id)}',
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _MonthStrip extends StatelessWidget {
  const _MonthStrip({
    required this.months,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> months;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return Container(
      height: 52,
      color: tokens.bandA,
      child: Row(
        children: [
          for (final month in months)
            Expanded(
              child: Semantics(
                selected:
                    month.year == selected.year &&
                    month.month == selected.month,
                button: true,
                child: InkWell(
                  onTap: () => onSelected(month),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: tokens.divider),
                        bottom: BorderSide(
                          color:
                              month.year == selected.year &&
                                  month.month == selected.month
                              ? tokens.brass
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      '${_monthShort(month.month)} ${month.year % 100}',
                      style: monoStyle(
                        context,
                        size: 12,
                        color:
                            month.year == selected.year &&
                                month.month == selected.month
                            ? tokens.brass
                            : tokens.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineRow extends ConsumerWidget {
  const _TimelineRow({
    required this.event,
    required this.favorite,
    required this.selected,
    required this.onFavorite,
    required this.onOpen,
  });

  final AstronomicalEvent event;
  final bool favorite;
  final bool selected;
  final VoidCallback onFavorite;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = AstravelaTokens.of(context);
    final local = LocalTimeService().atLocation(
      event.maximumUtc,
      event.presentationTimeZone,
    );
    final records = ref.watch(notificationControllerProvider).records;
    final scheduled = records.any(
      (record) =>
          record.eventId == event.id &&
          record.scheduleStatus == NotificationScheduleStatus.scheduled,
    );
    final supported = _supportsReminder(event);
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      decoration: BoxDecoration(
        color: selected ? tokens.bandA : tokens.surface,
        border: Border(
          left: BorderSide(
            color: selected ? tokens.brass : Colors.transparent,
            width: 2,
          ),
          bottom: BorderSide(color: tokens.divider),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 76,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${local.day.toString().padLeft(2, '0')} ${_monthShort(local.month)}',
                    style: monoStyle(
                      context,
                      color: selected ? tokens.brass : tokens.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}',
                    style: monoStyle(context, size: 12, color: tokens.muted),
                  ),
                ],
              ),
            ),
          ),
          Container(width: 1, height: 88, color: tokens.divider),
          Expanded(
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_visibilityLabel(event.localVisibility)} · ${event.provenance.sourceName}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: favorite
                          ? 'Quitar de favoritos'
                          : 'Guardar favorito',
                      onPressed: onFavorite,
                      icon: Icon(
                        favorite ? Icons.star : Icons.star_border,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(width: 1, height: 88, color: tokens.divider),
          _LineReminderControl(
            active: scheduled,
            available: supported,
            onPressed: () => showReminderSheet(context, ref, event),
          ),
        ],
      ),
    );
  }
}

class _LineReminderControl extends StatelessWidget {
  const _LineReminderControl({
    required this.active,
    required this.available,
    required this.onPressed,
  });

  final bool active;
  final bool available;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return Semantics(
      button: true,
      toggled: active,
      enabled: available,
      label: available
          ? active
                ? 'Recordatorio programado; abrir configuración'
                : 'Crear recordatorio'
          : 'Recordatorio no disponible para este evento',
      child: InkWell(
        key: const Key('agenda-reminder-control'),
        onTap: available ? onPressed : null,
        child: SizedBox(
          width: 56,
          child: Center(
            child: SizedBox(
              width: 24,
              height: 12,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 1,
                    color: available
                        ? active
                              ? tokens.brass
                              : tokens.muted
                        : tokens.outline,
                  ),
                  Positioned(
                    right: active ? 0 : null,
                    left: active ? null : 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active ? tokens.brass : tokens.surface,
                        border: Border.all(
                          color: available ? tokens.muted : tokens.outline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingAgenda extends StatelessWidget {
  const _LoadingAgenda();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      InstrumentHeader(
        label: 'Efemérides y tránsitos',
        title: 'Calendario Celeste',
      ),
      LinearProgressIndicator(minHeight: 2),
    ],
  );
}

class _AgendaMessage extends StatelessWidget {
  const _AgendaMessage({
    required this.title,
    required this.message,
    required this.action,
  });

  final String title;
  final String message;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const InstrumentHeader(
        label: 'Efemérides y tránsitos',
        title: 'Calendario Celeste',
      ),
      AvailabilityBand(
        title: title,
        message: message,
        action: OutlinedButton(
          onPressed: action,
          child: const Text('Reintentar'),
        ),
      ),
    ],
  );
}

bool _supportsReminder(AstronomicalEvent event) {
  final category = NotificationRuleEngine.categoryFor(event.type);
  return category != null &&
      NotificationRuleEngine.supportedCategories.contains(category) &&
      !event.isDemo &&
      (event.temporalPrecision == EventTemporalPrecision.minute ||
          event.temporalPrecision == EventTemporalPrecision.hour) &&
      event.maximumUtc.isAfter(DateTime.now().toUtc());
}

DateTime _monthOfFirst(List<AstronomicalEvent> events) {
  final event = events.firstOrNull;
  final date = event?.maximumUtc ?? DateTime.now().toUtc();
  return DateTime.utc(date.year, date.month);
}

String _visibilityLabel(EventLocalVisibility value) => switch (value) {
  EventLocalVisibility.global => 'Evento global',
  EventLocalVisibility.potentiallyVisible => 'Potencialmente visible',
  EventLocalVisibility.notGeometricallyVisible => 'No visible geométricamente',
  EventLocalVisibility.unknown => 'Visibilidad local desconocida',
};

String _monthShort(int month) => const [
  'ENE',
  'FEB',
  'MAR',
  'ABR',
  'MAY',
  'JUN',
  'JUL',
  'AGO',
  'SEP',
  'OCT',
  'NOV',
  'DIC',
][month - 1];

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
