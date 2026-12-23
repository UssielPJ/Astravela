import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/app_theme.dart';
import '../../home/application/home_controller.dart';
import '../../home/domain/observatory_models.dart';

class ForecastScreen extends ConsumerWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final snapshot = state.snapshot;
    return Scaffold(
      appBar: AppBar(title: const Text('Pronóstico')),
      body: switch (state.status) {
        HomeStatus.loading => const Center(child: CircularProgressIndicator()),
        HomeStatus.error => _Message(
          text: state.message ?? 'Error desconocido',
        ),
        _ when snapshot == null || snapshot.hours.isEmpty => const _Message(
          text: 'No hay pronóstico disponible para esta localidad.',
        ),
        _ => _ForecastContent(snapshot: snapshot),
      },
    );
  }
}

class _ForecastContent extends ConsumerWidget {
  const _ForecastContent({required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.read(localTimeServiceProvider);
    final source = snapshot.weatherProvenance?.sourceName ?? 'sin proveedor';
    String display(DateTime? value) => value == null
        ? 'No ocurre'
        : time.formatHour(value, snapshot.location.ianaTimeZone);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        const Text(
          'PRONÓSTICO Y ASTRONOMÍA',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: AstroColors.navigation,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          snapshot.location.label,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Clima PRONOSTICADO por $source · posiciones CALCULADAS localmente. '
          'No constituyen una garantía de observación.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (snapshot.dailyAstronomy case final astronomy?) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sol y oscuridad · CALCULADO',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      Text('Amanecer ${display(astronomy.sunriseUtc)}'),
                      Text('Atardecer ${display(astronomy.sunsetUtc)}'),
                      Text(
                        'Oscuridad ${display(astronomy.astronomicalDuskUtc)}–'
                        '${display(astronomy.astronomicalDawnUtc)}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Text('Horas mostradas', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final hour in snapshot.hours) _ForecastHourCard(hour: hour),
        if (snapshot.observationWindows.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Ventanas de observación',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            'La ventana geométrica usa altura y oscuridad; la estimada añade Luna y clima.',
            style: TextStyle(fontSize: 12, color: AstroColors.textSecondary),
          ),
          const SizedBox(height: 8),
          for (final window in snapshot.observationWindows)
            _WindowRow(
              window: window,
              timeZone: snapshot.location.ianaTimeZone,
            ),
        ],
      ],
    );
  }
}

class _ForecastHourCard extends StatelessWidget {
  const _ForecastHourCard({required this.hour});

  final ObservationHour hour;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hour.localTimeLabel,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              Text('Nubes ${hour.cloudPercent}% · PRONÓSTICO'),
              if (hour.temperatureCelsius != null)
                Text('${hour.temperatureCelsius!.toStringAsFixed(1)} °C'),
              Text('Luna ${hour.moonIlluminationPercent}% · CALCULADO'),
              Text(
                'Oscuridad astronómica: '
                '${hour.isAstronomicallyDark == true ? 'sí' : 'no'}',
              ),
              if (hour.sunElevationDegrees != null)
                Text(
                  'Sol ${hour.sunElevationDegrees!.toStringAsFixed(1)}° el.',
                ),
              if (hour.moonElevationDegrees != null)
                Text(
                  'Luna ${hour.moonElevationDegrees!.toStringAsFixed(1)}° el.',
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _WindowRow extends ConsumerWidget {
  const _WindowRow({required this.window, required this.timeZone});

  final ObservationWindowSummary window;
  final String timeZone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.read(localTimeServiceProvider);
    String interval(DateTime? start, DateTime? end) =>
        start == null || end == null
        ? 'sin ventana'
        : '${time.formatHour(start, timeZone)}–${time.formatHour(end, timeZone)}';
    return Card(
      child: ListTile(
        title: Text(window.bodyName),
        subtitle: Text(
          'Geométrica: ${interval(window.geometricStartUtc, window.geometricEndUtc)}\n'
          'Estimada con clima: '
          '${interval(window.weatherEstimatedStartUtc, window.weatherEstimatedEndUtc)}',
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(padding: const EdgeInsets.all(24), child: Text(text)),
  );
}
