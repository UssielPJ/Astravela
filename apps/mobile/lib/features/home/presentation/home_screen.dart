import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_settings.dart';
import '../../../core/time/local_time_service.dart';
import '../../../design_system/app_theme.dart';
import '../../events/domain/astronomical_event.dart';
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
            message: state.message ?? 'Error recuperable',
            action: () => ref.read(homeControllerProvider.notifier).load(),
          ),
          HomeStatus.empty => _MessageState(
            icon: Icons.nightlight_outlined,
            title: 'Sin datos disponibles',
            message: 'No hay horas de observación en este fixture.',
            action: () => ref.read(homeControllerProvider.notifier).load(),
          ),
          HomeStatus.offline => _MessageState(
            icon: Icons.cloud_off_outlined,
            title: 'Sin conexión',
            message: 'Mostrando solo contenido local disponible.',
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
    final settings = ref.watch(appSettingsProvider);
    final unreadNotifications = ref.watch(
      notificationControllerProvider.select((value) => value.unreadCount),
    );
    return CustomScrollView(
      key: const Key('home-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            location: data.location.label,
            localDateTime: state.localDateTimeLabel,
            unreadNotifications: unreadNotifications,
            onLocationTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => const LocationSearchSheet(),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _DemoBanner(
              redMode: settings.redMode,
              hasCalculatedAstronomy: data.dailyAstronomy != null,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _WeatherStatusBanner(
              snapshot: data,
              refreshing: state.refreshingWeather,
              onRefresh: ref
                  .read(homeControllerProvider.notifier)
                  .refreshWeather,
              onSelectLocation: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => const LocationSearchSheet(),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _Hero(
              event: data.event,
              reduceMotion: settings.reduceMotion,
              redMode: settings.redMode,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _Conditions(
              hour: hour,
              hasWeather: data.weatherProvenance != null,
              weatherSource: data.weatherProvenance?.sourceName,
            ),
          ),
        ),
        if (data.dailyAstronomy != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: _DailyAstronomy(
                summary: data.dailyAstronomy!,
                timeZone: data.location.ianaTimeZone,
              ),
            ),
          ),
        if (hour.planetPositions.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(child: _PlanetaryPositions(hour: hour)),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _VisibilitySection(
              hours: data.hours,
              selectedIndex: state.selectedHourIndex,
              hasWeather: data.weatherProvenance != null,
              onSelected: ref.read(homeControllerProvider.notifier).selectHour,
            ),
          ),
        ),
        if (data.observationWindows.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: _ObservationWindows(
                windows: data.observationWindows,
                timeZone: data.location.ianaTimeZone,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _SectionHeading(
              title: 'Próximos en el cielo',
              action: 'Ver eventos',
              onTap: () => context.go('/eventos'),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverList.separated(
            itemCount: data.objects.length,
            itemBuilder: (context, index) =>
                _ObjectCard(object: data.objects[index]),
            separatorBuilder: (_, _) => const SizedBox(height: 10),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 28, 20, 12),
          sliver: SliverToBoxAdapter(
            child: Text(
              'EXPLORAR EL OBSERVATORIO',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: AstroColors.textSecondary,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverToBoxAdapter(child: _QuickActions()),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.location,
    required this.localDateTime,
    required this.unreadNotifications,
    required this.onLocationTap,
  });
  final String location;
  final String? localDateTime;
  final int unreadNotifications;
  final VoidCallback onLocationTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 8, 4),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Theme.of(context).colorScheme.primary),
          ),
          child: CustomPaint(
            painter: _OrbitMarkPainter(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            key: const Key('location-selector'),
            borderRadius: BorderRadius.circular(12),
            onTap: onLocationTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ASTRAVELA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AstroColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          location,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const Icon(Icons.expand_more, size: 16),
                    ],
                  ),
                  if (localDateTime != null)
                    Text(
                      localDateTime!,
                      key: const Key('location-local-time'),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AstroColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Alertas',
          onPressed: () => context.push('/alertas'),
          icon: Badge(
            isLabelVisible: unreadNotifications > 0,
            label: Text('$unreadNotifications'),
            child: const Icon(Icons.notifications_none),
          ),
        ),
      ],
    ),
  );
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner({
    required this.redMode,
    required this.hasCalculatedAstronomy,
  });
  final bool redMode;
  final bool hasCalculatedAstronomy;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: (redMode ? AstroColors.redAccent : AstroColors.navigation)
          .withValues(alpha: .1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: (redMode ? AstroColors.redAccent : AstroColors.navigation)
            .withValues(alpha: .32),
      ),
    ),
    child: Row(
      children: [
        Icon(Icons.science_outlined, size: 18),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            hasCalculatedAstronomy
                ? 'MIXTO · Astronomía y evento calculados; objetos y AstroScore DEMO'
                : 'DATOS DE DEMOSTRACIÓN · Evento, Luna, oscuridad y AstroScore',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
            ),
          ),
        ),
      ],
    ),
  );
}

class _WeatherStatusBanner extends ConsumerWidget {
  const _WeatherStatusBanner({
    required this.snapshot,
    required this.refreshing,
    required this.onRefresh,
    required this.onSelectLocation,
  });

  final HomeSnapshot snapshot;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onSelectLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provenance = snapshot.weatherProvenance;
    final hasSelection = snapshot.hasSelectedLocation;
    final stale = snapshot.weatherIsStale;
    final color = stale || (hasSelection && provenance == null)
        ? AstroColors.warning
        : AstroColors.favorable;
    final text = !hasSelection
        ? 'SELECCIONA UNA LOCALIDAD · Activa el pronóstico real'
        : provenance == null
        ? 'PRONÓSTICO NO DISPONIBLE · Se conservan datos DEMO'
        : stale
        ? 'SIN CONEXIÓN · Pronóstico guardado y desactualizado'
        : snapshot.weatherIsCached
        ? 'PRONÓSTICO GUARDADO · Open-Meteo'
        : 'PRONÓSTICO ACTUALIZADO · Open-Meteo';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Row(
        children: [
          Icon(
            !hasSelection
                ? Icons.add_location_alt_outlined
                : stale
                ? Icons.cloud_off_outlined
                : Icons.cloud_queue,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  key: const Key('weather-status'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .35,
                  ),
                ),
                if (provenance != null)
                  Text(
                    'Consultado ${ref.read(localTimeServiceProvider).formatHour(provenance.retrievedAt, snapshot.location.ianaTimeZone)}'
                    ' · fuente ${provenance.sourceName}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AstroColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (refreshing)
            const Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: hasSelection ? 'Actualizar pronóstico' : 'Elegir lugar',
              onPressed: hasSelection ? onRefresh : onSelectLocation,
              icon: Icon(hasSelection ? Icons.refresh : Icons.chevron_right),
            ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.event,
    required this.reduceMotion,
    required this.redMode,
  });
  final AstronomicalEvent event;
  final bool reduceMotion;
  final bool redMode;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '${event.title}. ${_eventVisibility(event)}',
    child: Container(
      height: 310,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: redMode ? const Color(0xFF5C201D) : AstroColors.technical,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _SkyPainter(
                redMode: redMode,
                phase: reduceMotion ? 0 : 1,
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Color(0x33050812),
                  Color(0xF0050812),
                ],
                stops: [0, .42, 1],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _eventCategory(event),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: redMode
                              ? AstroColors.redAccent
                              : AstroColors.celestial,
                        ),
                      ),
                    ),
                    const Icon(Icons.auto_awesome, size: 18),
                  ],
                ),
                const Spacer(),
                Text(
                  'TU CIELO ESTA NOCHE',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.5,
                    color: Theme.of(context).colorScheme.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 17),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        LocalTimeService().formatDateTime(
                          event.maximumUtc,
                          event.presentationTimeZone,
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  _eventVisibility(event),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const Key('explore-event'),
                  onPressed: () =>
                      context.push('/evento/${Uri.encodeComponent(event.id)}'),
                  icon: const Icon(Icons.arrow_outward),
                  label: const Text('Explorar fenómeno'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

String _eventCategory(AstronomicalEvent event) => switch (event.type) {
  AstronomicalEventType.lunarPhase => 'FASE LUNAR · CALCULADA',
  AstronomicalEventType.season => 'ESTACIÓN ASTRONÓMICA · CALCULADA',
  _ =>
    event.isDemo ? '${event.type.name.toUpperCase()} · DEMO' : event.type.name,
};

String _eventVisibility(AstronomicalEvent event) =>
    switch (event.localVisibility) {
      EventLocalVisibility.global => 'Evento global',
      EventLocalVisibility.potentiallyVisible =>
        'Potencialmente visible · no garantiza cielo despejado',
      EventLocalVisibility.notGeometricallyVisible =>
        'No visible geométricamente desde la ubicación',
      EventLocalVisibility.unknown =>
        event.localAssessmentNote ?? 'Visibilidad local desconocida',
    };

class _Conditions extends StatelessWidget {
  const _Conditions({
    required this.hour,
    required this.hasWeather,
    required this.weatherSource,
  });
  final ObservationHour hour;
  final bool hasWeather;
  final String? weatherSource;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionHeading(
        title: 'Condiciones de observación',
        action: 'Detalles',
        onTap: () => context.push('/pronostico'),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              SizedBox(
                width: 116,
                height: 116,
                child: CustomPaint(
                  painter: _GaugePainter(
                    value: hour.score,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${hour.score}',
                          key: const Key('score-value'),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'ASTROSCORE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hour.summary,
                      key: const Key('score-summary'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${hour.localTimeLabel} · AstroScore orientativo DEMO',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (hasWeather) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Métricas meteorológicas: PRONÓSTICO · $weatherSource',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AstroColors.favorable,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Metric(
                          label: hasWeather ? 'Nubes · prev.' : 'Nubes · DEMO',
                          value: '${hour.cloudPercent}%',
                        ),
                        _Metric(
                          label: hour.moonElevationDegrees == null
                              ? 'Luna · DEMO'
                              : 'Luna · calculada',
                          value: '${hour.moonIlluminationPercent}%',
                        ),
                        _Metric(
                          label: hour.isAstronomicallyDark == null
                              ? 'Oscuridad · DEMO'
                              : 'Oscuridad astronómica',
                          value: hour.isAstronomicallyDark == null
                              ? '${hour.darknessPercent}%'
                              : hour.isAstronomicallyDark!
                              ? 'Sí'
                              : 'No',
                        ),
                        if (hour.sunElevationDegrees != null)
                          _Metric(
                            label: 'Sol · calculado',
                            value:
                                '${hour.sunElevationDegrees!.toStringAsFixed(1)}° el. · ${hour.sunAzimuthDegrees!.toStringAsFixed(0)}° az.',
                          ),
                        if (hour.moonElevationDegrees != null)
                          _Metric(
                            label: 'Luna · posición',
                            value:
                                '${hour.moonElevationDegrees!.toStringAsFixed(1)}° el. · ${hour.moonAzimuthDegrees!.toStringAsFixed(0)}° az.',
                          ),
                        if (hour.temperatureCelsius != null)
                          _Metric(
                            label: 'Temperatura',
                            value:
                                '${hour.temperatureCelsius!.toStringAsFixed(1)} °C',
                          ),
                        if (hour.relativeHumidityPercent != null)
                          _Metric(
                            label: 'Humedad',
                            value: '${hour.relativeHumidityPercent!.round()}%',
                          ),
                        if (hour.windSpeedKph != null)
                          _Metric(
                            label: 'Viento',
                            value:
                                '${hour.windSpeedKph!.toStringAsFixed(1)} km/h'
                                '${hour.windDirectionDegrees == null ? '' : ' · ${hour.windDirectionDegrees!.round()}°'}',
                          ),
                        if (hour.precipitationMillimeters != null)
                          _Metric(
                            label: 'Precipitación',
                            value:
                                '${hour.precipitationMillimeters!.toStringAsFixed(1)} mm',
                          ),
                        if (hour.visibilityMeters != null)
                          _Metric(
                            label: 'Visibilidad met.',
                            value:
                                '${(hour.visibilityMeters! / 1000).toStringAsFixed(1)} km',
                          ),
                        if (hour.dewPointCelsius != null)
                          _Metric(
                            label: 'Punto de rocío',
                            value:
                                '${hour.dewPointCelsius!.toStringAsFixed(1)} °C',
                          ),
                        if (hour.cloudCoverLowPercent != null)
                          _Metric(
                            label: 'Nube baja/media/alta',
                            value:
                                '${hour.cloudCoverLowPercent!.round()}/'
                                '${hour.cloudCoverMidPercent?.round() ?? '—'}/'
                                '${hour.cloudCoverHighPercent?.round() ?? '—'}%',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AstroColors.technical),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AstroColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _DailyAstronomy extends ConsumerWidget {
  const _DailyAstronomy({required this.summary, required this.timeZone});

  final DailyAstronomySummary summary;
  final String timeZone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.read(localTimeServiceProvider);
    String display(DateTime? value, String missing) =>
        value == null ? missing : time.formatHour(value, timeZone);
    final sunriseMissing = summary.sunriseState == 'alwaysAbove'
        ? 'Sol sobre el horizonte todo el día'
        : 'Sin amanecer (noche polar)';
    final darknessMissing = summary.astronomicalTwilightState == 'alwaysAbove'
        ? 'Sin oscuridad astronómica'
        : 'Oscuridad durante todo el día';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.wb_twilight_outlined, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sol y oscuridad · CALCULADO',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Metric(
                  label: 'Amanecer',
                  value: display(summary.sunriseUtc, sunriseMissing),
                ),
                _Metric(
                  label: 'Atardecer',
                  value: display(summary.sunsetUtc, sunriseMissing),
                ),
                _Metric(
                  label: 'Fin oscuridad astronómica',
                  value: display(summary.astronomicalDawnUtc, darknessMissing),
                ),
                _Metric(
                  label: 'Inicio oscuridad astronómica',
                  value: display(summary.astronomicalDuskUtc, darknessMissing),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Meeus/VSOP87B local · ${summary.methodVersion} · sin red',
              style: const TextStyle(
                fontSize: 10,
                color: AstroColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanetaryPositions extends StatelessWidget {
  const _PlanetaryPositions({required this.hour});

  final ObservationHour hour;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Planetas · CALCULADO · ${hour.localTimeLabel}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Posición geométrica; estar sobre el horizonte no garantiza visibilidad.',
            style: TextStyle(fontSize: 11, color: AstroColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final planet in hour.planetPositions)
                _Metric(
                  label: planet.name,
                  value:
                      '${planet.elevationDegrees.toStringAsFixed(1)}° el. · '
                      '${planet.azimuthDegrees.toStringAsFixed(0)}° az. · '
                      '${planet.isAboveHorizon ? 'sobre horizonte' : 'bajo horizonte'}',
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ObservationWindows extends ConsumerWidget {
  const _ObservationWindows({required this.windows, required this.timeZone});

  final List<ObservationWindowSummary> windows;
  final String timeZone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.read(localTimeServiceProvider);
    String interval(DateTime? start, DateTime? end) {
      if (start == null || end == null) return 'Sin ventana en este intervalo';
      return '${time.formatHour(start, timeZone)}–${time.formatHour(end, timeZone)}';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ventanas de observación · CALCULADO',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Geométrica = altura + oscuridad. Estimada = además Luna y pronóstico disponible.',
              style: TextStyle(fontSize: 11, color: AstroColors.textSecondary),
            ),
            const SizedBox(height: 12),
            for (final window in windows) ...[
              Text(
                window.bodyName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                'Geométrica: ${interval(window.geometricStartUtc, window.geometricEndUtc)}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'Estimada con clima: ${interval(window.weatherEstimatedStartUtc, window.weatherEstimatedEndUtc)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AstroColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              'Limitado al pronóstico cargado: '
              '${time.formatHour(windows.first.forecastStartUtc, timeZone)}–'
              '${time.formatHour(windows.first.forecastEndUtc, timeZone)}. '
              'No es garantía de observación.',
              style: const TextStyle(
                fontSize: 10,
                color: AstroColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisibilitySection extends StatelessWidget {
  const _VisibilitySection({
    required this.hours,
    required this.selectedIndex,
    required this.hasWeather,
    required this.onSelected,
  });
  final List<ObservationHour> hours;
  final int selectedIndex;
  final bool hasWeather;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionHeading(title: 'Visibilidad por hora'),
      const SizedBox(height: 6),
      Text(
        hasWeather
            ? 'Hora local · AstroScore DEMO; clima PRONOSTICADO por Open-Meteo'
            : 'Hora local ficticia · calidad prevista DEMO',
        style: const TextStyle(fontSize: 12, color: AstroColors.textSecondary),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
          child: Column(
            children: [
              SizedBox(
                height: 120,
                width: double.infinity,
                child: CustomPaint(
                  painter: _ChartPainter(
                    hours: hours,
                    selectedIndex: selectedIndex,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(hours.length, (index) {
                  final selected = selectedIndex == index;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: selected,
                      label:
                          '${hours[index].localTimeLabel}, puntuación ${hours[index].score}',
                      child: InkWell(
                        key: Key('hour-$index'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => onSelected(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                      .withValues(alpha: .14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            hours[index].localTimeLabel.substring(0, 2),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: selected
                                  ? Theme.of(context).colorScheme.primary
                                  : AstroColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
    ],
  );
}

class _ObjectCard extends StatelessWidget {
  const _ObjectCard({required this.object});
  final CelestialObject object;
  String? get _skyObjectId => switch (object.id) {
    'jupiter-demo' => 'body:jupiter',
    _ => null,
  };
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.push(
        _skyObjectId == null ? '/cielo' : '/cielo?object=$_skyObjectId',
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Theme.of(context).colorScheme.secondary,
                    AstroColors.deepSpace.withValues(alpha: .25),
                    Colors.transparent,
                  ],
                ),
              ),
              child: const Icon(
                Icons.circle,
                size: 15,
                color: AstroColors.celestial,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    object.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    object.objectClass,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${object.windowLabel} · ${object.altitudeDegrees.toStringAsFixed(0)}° ${object.directionLabel}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    childAspectRatio: 1.7,
    children: [
      _QuickAction(
        icon: Icons.blur_circular,
        label: 'Mapa celeste',
        onTap: () => context.go('/cielo'),
      ),
      _QuickAction(
        icon: Icons.explore_outlined,
        label: 'Brújula',
        onTap: () => context.push('/brujula'),
      ),
      _QuickAction(
        icon: Icons.map_outlined,
        label: 'Cielos oscuros',
        onTap: () => context.go('/mapas'),
      ),
      _QuickAction(
        icon: Icons.notifications_active_outlined,
        label: 'Alertas',
        onTap: () => context.push('/alertas'),
      ),
    ],
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text('Preparando el observatorio local…'),
      ],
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
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 54),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: action,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    ),
  );
}

class _OrbitMarkPainter extends CustomPainter {
  const _OrbitMarkPainter({required this.color});
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawArc(
      Rect.fromCenter(center: center, width: 25, height: 13),
      -.5,
      math.pi * 1.7,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(
      center + const Offset(7, -5),
      2.4,
      Paint()..color = color,
    );
    canvas.drawLine(
      Offset(8, size.height * .7),
      Offset(size.width - 8, size.height * .7),
      Paint()..color = color.withValues(alpha: .5),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter({required this.redMode, required this.phase});
  final bool redMode;
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: redMode
              ? const [Color(0xFF300B0B), Color(0xFF0D0202)]
              : const [Color(0xFF18224F), Color(0xFF0A1934), Color(0xFF050812)],
        ).createShader(rect),
    );
    final nebula = Paint()
      ..shader =
          RadialGradient(
            colors: [
              (redMode ? AstroColors.redAccent : AstroColors.deepSpace)
                  .withValues(alpha: .36),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * .72, size.height * .28),
              radius: size.width * .46,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * .72, size.height * .28),
      size.width * .46,
      nebula,
    );
    final starPaint = Paint()
      ..color = redMode ? const Color(0xFFFFA09B) : AstroColors.textPrimary;
    for (var i = 0; i < 52; i++) {
      final x = ((i * 73 + 19) % 101) / 101 * size.width;
      final y = ((i * 47 + 11) % 97) / 97 * size.height * .72;
      final radius = .45 + (i % 4) * .35 + phase * .05;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        starPaint
          ..color = starPaint.color.withValues(alpha: .35 + (i % 5) * .12),
      );
    }
    final horizon = Path()
      ..moveTo(0, size.height * .72)
      ..quadraticBezierTo(
        size.width * .34,
        size.height * .59,
        size.width * .58,
        size.height * .76,
      )
      ..quadraticBezierTo(
        size.width * .82,
        size.height * .64,
        size.width,
        size.height * .7,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      horizon,
      Paint()
        ..color = redMode ? const Color(0xFF160303) : const Color(0xFF060B14),
    );
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.redMode != redMode || oldDelegate.phase != phase;
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({required this.value, required this.color});
  final int value;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    const segments = 20;
    for (var i = 0; i < segments; i++) {
      final active = i < (value / 100 * segments).round();
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2 + i * math.pi * 2 / segments,
        math.pi * 2 / segments - .06,
        false,
        Paint()
          ..color = active ? color : AstroColors.technical
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.hours,
    required this.selectedIndex,
    required this.color,
  });
  final List<ObservationHour> hours;
  final int selectedIndex;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AstroColors.technical.withValues(alpha: .7)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = i * size.height / 3;
      canvas.drawLine(Offset.zero.translate(0, y), Offset(size.width, y), grid);
    }
    if (hours.length < 2) return;
    final path = Path();
    final points = <Offset>[];
    for (var i = 0; i < hours.length; i++) {
      final point = Offset(
        i * size.width / (hours.length - 1),
        size.height - hours[i].score / 100 * size.height,
      );
      points.add(point);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .28), color.withValues(alpha: .01)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(
        points[i],
        i == selectedIndex ? 5 : 3,
        Paint()..color = i == selectedIndex ? color : AstroColors.textSecondary,
      );
    }
    final selected = points[selectedIndex];
    canvas.drawLine(
      Offset(selected.dx, 0),
      Offset(selected.dx, size.height),
      Paint()
        ..color = color.withValues(alpha: .35)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) =>
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.hours != hours ||
      oldDelegate.color != color;
}
