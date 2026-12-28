import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_settings.dart';
import '../../../core/time/local_time_service.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/instrument_components.dart';
import '../../location/presentation/location_search_sheet.dart';
import '../../notifications/application/notification_controller.dart';
import '../application/home_controller.dart';
import '../domain/observatory_models.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (state.status) {
          HomeStatus.loading => const _LoadingState(),
          HomeStatus.error => _MessageState(
            icon: Icons.error_outline,
            title: 'No pudimos abrir el observatorio',
            message: state.message ?? 'Error recuperable.',
            action: () => ref.read(homeControllerProvider.notifier).load(),
          ),
          HomeStatus.empty => _MessageState(
            icon: Icons.nightlight_outlined,
            title: 'Sin datos disponibles',
            message: 'No hay horas de observación disponibles.',
            action: () => ref.read(homeControllerProvider.notifier).load(),
          ),
          HomeStatus.offline => _MessageState(
            icon: Icons.cloud_off_outlined,
            title: 'Sin conexión',
            message: 'Solo está disponible el contenido local guardado.',
            action: () => ref.read(homeControllerProvider.notifier).load(),
          ),
          HomeStatus.ready => _HomeContent(state: state),
        },
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = state.snapshot!;
    final hour = state.selectedHour!;
    final tokens = AstravelaTokens.of(context);
    final settings = ref.watch(appSettingsProvider);
    final unread = ref.watch(
      notificationControllerProvider.select((value) => value.unreadCount),
    );
    final controller = ref.read(homeControllerProvider.notifier);
    final weatherAvailable = data.weatherProvenance != null;
    final conditionTitle = weatherAvailable
        ? '${hour.cloudPercent}% de nubosidad · ${hour.summary}'
        : 'Pronóstico no disponible';
    final estimatedWindow = data.observationWindows
        .where((value) => value.weatherEstimatedStartUtc != null)
        .firstOrNull;

    return CustomScrollView(
      key: const Key('home-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: InstrumentHeader(
            label: 'Estación activa',
            title: data.location.label,
            onTap: () => _openLocation(context),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.localDateTimeLabel != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 112),
                    child: Text(
                      state.localDateTimeLabel!,
                      maxLines: 2,
                      textAlign: TextAlign.right,
                      style: monoStyle(context, size: 11, color: tokens.brass),
                    ),
                  ),
                IconButton(
                  tooltip: 'Alertas',
                  onPressed: () => context.push('/alertas'),
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                ),
                IconButton(
                  tooltip: 'Ajustes',
                  onPressed: () => context.push('/perfil'),
                  icon: const Icon(Icons.tune),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: EditorialBand(
            eyebrow: 'Condiciones de observación',
            title: conditionTitle,
            subtitle: _weatherContext(data),
          ),
        ),
        SliverToBoxAdapter(
          child: _PrimaryMetrics(
            window: estimatedWindow,
            cloudPercent: weatherAvailable ? hour.cloudPercent : null,
            timeZone: data.location.ianaTimeZone,
          ),
        ),
        SliverToBoxAdapter(
          child: _MetricsMatrix(hour: hour, hasWeather: weatherAvailable),
        ),
        SliverToBoxAdapter(
          child: Container(
            color: tokens.surface,
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'ASTROSCORE EXPERIMENTAL · DEMO',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                Text(
                  '${hour.score}',
                  key: const Key('score-value'),
                  style: monoStyle(context, color: tokens.warn),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: AvailabilityBand(
            title: 'Datos de demostración separados',
            message: 'El evento editorial y AstroScore siguen marcados como DEMO. Pronóstico y astronomía calculada conservan su procedencia independiente.',
            icon: Icons.science_outlined,
          ),
        ),
        SliverToBoxAdapter(
          child: InstrumentSectionHeader(
            title: 'Selección horaria',
            trailing: TextButton(
              onPressed: () => context.push('/pronostico'),
              child: const Text('Detalles'),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 78,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              scrollDirection: Axis.horizontal,
              itemCount: data.hours.length,
              separatorBuilder: (_, _) => const SizedBox(width: 1),
              itemBuilder: (context, index) {
                final item = data.hours[index];
                final selected = index == state.selectedHourIndex;
                return Semantics(
                  selected: selected,
                  button: true,
                  label:
                      '${item.localTimeLabel}, nubosidad ${item.cloudPercent} por ciento',
                  child: InkWell(
                    key: Key('hour-$index'),
                    onTap: () => controller.selectHour(index),
                    child: Container(
                      width: 76,
                      decoration: BoxDecoration(
                        color: selected ? tokens.bandA : tokens.surface,
                        border: Border(
                          bottom: BorderSide(
                            color: selected ? tokens.brass : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.localTimeLabel,
                            style: monoStyle(
                              context,
                              size: 12,
                              color: selected ? tokens.brass : tokens.text,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${item.cloudPercent}% nubes',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: InstrumentSectionHeader(
            title: 'Próximo evento verificado',
            trailing: TextButton(
              onPressed: () => context.go('/eventos'),
              child: const Text('Agenda'),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _TechnicalRow(
            selected: true,
            title: data.event.title,
            metadata:
                '${data.event.provenance.sourceName} · ${data.event.presentationTimeZone}',
            value: LocalTimeService().formatHour(
              data.event.maximumUtc,
              data.event.presentationTimeZone,
            ),
            actionKey: const Key('explore-event'),
            onTap: () =>
                context.push('/evento/${Uri.encodeComponent(data.event.id)}'),
          ),
        ),
        SliverToBoxAdapter(
          child: InstrumentSectionHeader(
            title: 'Objetos para observar · ${data.objects.length}',
          ),
        ),
        SliverList.builder(
          itemCount: data.objects.length,
          itemBuilder: (context, index) {
            final object = data.objects[index];
            return _TechnicalRow(
              title: object.name,
              metadata:
                  '${object.objectClass} · Alt ${object.altitudeDegrees.toStringAsFixed(0)}° ${object.directionLabel}',
              value: object.windowLabel,
              onTap: () => context.go(
                Uri(
                  path: '/cielo',
                  queryParameters: {'object': object.id},
                ).toString(),
              ),
            );
          },
        ),
        SliverToBoxAdapter(
          child: _AccessGrid(
            onForecast: () => context.push('/pronostico'),
            onCompass: () => context.push('/brujula'),
            onMap: () => context.go('/cielo'),
            onLight: () => context.go('/mapas'),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              settings.redMode
                  ? 'Modo rojo activo · Movimiento ${settings.reduceMotion ? 'reducido' : 'normal'}'
                  : 'Astravela · Observatorio de campo contemporáneo',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ],
    );
  }
}

class _PrimaryMetrics extends StatelessWidget {
  const _PrimaryMetrics({
    required this.window,
    required this.cloudPercent,
    required this.timeZone,
  });

  final ObservationWindowSummary? window;
  final int? cloudPercent;
  final String timeZone;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    final start = window?.weatherEstimatedStartUtc;
    final end = window?.weatherEstimatedEndUtc;
    final windowLabel = start == null || end == null
        ? 'No disponible'
        : '${LocalTimeService().formatHour(start, timeZone)}–${LocalTimeService().formatHour(end, timeZone)}';
    return Container(
      decoration: BoxDecoration(
        color: tokens.bandA,
        border: Border(bottom: BorderSide(color: tokens.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InstrumentMetric(
              label: 'Ventana estimada',
              value: windowLabel,
              note: window == null
                  ? 'Sin cobertura suficiente'
                  : 'Geometría + pronóstico disponible',
              highlight: true,
            ),
          ),
          Expanded(
            child: InstrumentMetric(
              label: 'Nubosidad',
              value: cloudPercent == null ? '—' : '$cloudPercent%',
              note: cloudPercent == null
                  ? 'No disponible'
                  : 'Pronóstico horario',
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsMatrix extends StatelessWidget {
  const _MetricsMatrix({required this.hour, required this.hasWeather});

  final ObservationHour hour;
  final bool hasWeather;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = constraints.maxWidth >= 520 || scale <= 1.3 ? 3 : 1;
      final values = [
        (
          'Temperatura',
          hasWeather && hour.temperatureCelsius != null
              ? '${hour.temperatureCelsius!.toStringAsFixed(1)} °C'
              : '—',
          hasWeather ? 'Open-Meteo' : 'No disponible',
        ),
        (
          'Humedad',
          hasWeather && hour.relativeHumidityPercent != null
              ? '${hour.relativeHumidityPercent!.toStringAsFixed(0)}%'
              : '—',
          hasWeather ? 'Pronóstico' : 'No disponible',
        ),
        ('Luna', '${hour.moonIlluminationPercent}%', 'Iluminación calculada'),
      ];
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent: columns == 1 ? 148 : 122,
        ),
        itemCount: values.length,
        itemBuilder: (context, index) => InstrumentMetric(
          label: values[index].$1,
          value: values[index].$2,
          note: values[index].$3,
          highlight: index == 2,
        ),
      );
    },
  );
}

class _TechnicalRow extends StatelessWidget {
  const _TechnicalRow({
    required this.title,
    required this.metadata,
    required this.value,
    required this.onTap,
    this.selected = false,
    this.actionKey,
  });

  final String title;
  final String metadata;
  final String value;
  final VoidCallback onTap;
  final bool selected;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        key: actionKey,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metadata,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                value,
                textAlign: TextAlign.right,
                style: monoStyle(
                  context,
                  color: selected ? tokens.brass : tokens.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccessGrid extends StatelessWidget {
  const _AccessGrid({
    required this.onForecast,
    required this.onCompass,
    required this.onMap,
    required this.onLight,
  });

  final VoidCallback onForecast;
  final VoidCallback onCompass;
  final VoidCallback onMap;
  final VoidCallback onLight;

  @override
  Widget build(BuildContext context) {
    final actions = [
      ('Pronóstico', Icons.cloud_outlined, onForecast),
      ('Brújula', Icons.explore_outlined, onCompass),
      ('Mapa celeste', Icons.public, onMap),
      ('Radiancia', Icons.contrast_outlined, onLight),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.6,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) => OutlinedButton.icon(
        onPressed: actions[index].$3,
        icon: Icon(actions[index].$2),
        label: Text(actions[index].$1),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      InstrumentHeader(
        label: 'Estación activa',
        title: 'Cargando observatorio',
      ),
      LinearProgressIndicator(minHeight: 2),
      AvailabilityBand(
        title: 'Preparando datos locales',
        message: 'Astronomía, calendario y caché se cargan sin inventar valores ausentes.',
      ),
    ],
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
  Widget build(BuildContext context) => Column(
    children: [
      const InstrumentHeader(label: 'Observatorio', title: 'Astravela'),
      AvailabilityBand(
        title: title,
        message: message,
        icon: icon,
        action: OutlinedButton(
          onPressed: action,
          child: const Text('Reintentar'),
        ),
      ),
    ],
  );
}

void _openLocation(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => const LocationSearchSheet(),
);

String _weatherContext(HomeSnapshot data) {
  final provenance = data.weatherProvenance;
  if (provenance == null) {
    return data.hasSelectedLocation
        ? data.weatherMessage ??
              'Pronóstico no disponible; astronomía local permanece calculada.'
        : 'Selecciona una localidad para solicitar pronóstico explícitamente.';
  }
  final freshness = data.weatherIsStale
      ? 'CADUCADO'
      : data.weatherIsCached
      ? 'EN CACHÉ'
      : 'ACTUALIZADO';
  return 'PRONÓSTICO $freshness · ${provenance.sourceName} · Astronomía CALCULADA';
}
