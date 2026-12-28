import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre/maplibre.dart' hide MapController;

import '../../../design_system/app_theme.dart';
import '../../../design_system/instrument_components.dart';
import '../../location/domain/observer_location.dart';
import '../../weather/domain/weather_models.dart';
import '../application/map_controller.dart';
import '../domain/map_models.dart';

class MapsScreen extends ConsumerWidget {
  const MapsScreen({super.key});

  static const _blankStyle = '''{
    "version": 8,
    "name": "Astravela local",
    "sources": {},
    "layers": [{"id":"background","type":"background","paint":{"background-color":"#050812"}}]
  }''';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mapControllerProvider);
    final controller = ref.read(mapControllerProvider.notifier);
    return Scaffold(
      body: Column(
        children: [
          InstrumentHeader(
            label: 'CARTOGRAFÍA DE LUZ NOCTURNA',
            title: 'Radiancia nocturna',
            trailing: IconButton(
              tooltip: 'Buscar localidad',
              onPressed: () => _search(context, controller),
              icon: const Icon(Icons.search),
            ),
          ),
          Expanded(
            child: switch (state.status) {
              MapLoadStatus.loading => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Cargando mapa local',
                ),
              ),
              MapLoadStatus.error => _ErrorState(
                message: state.message ?? 'No fue posible abrir el mapa.',
                retry: controller.load,
              ),
              MapLoadStatus.ready => _ReadyMap(
                state: state,
                onTap: controller.selectPoint,
                onSave: () => _save(context, controller, state),
                onCompare: controller.toggleComparison,
                onRemove: controller.removePlace,
                onLayerVisible: controller.setLightLayerVisible,
                onLayerOpacity: controller.setLightLayerOpacity,
                onInspect: controller.inspectSelected,
                onInspectSaved: controller.inspectSaved,
                onSelectSaved: controller.selectSavedPlace,
                onSetPrimary: controller.setPrimary,
                onSelectPoint: controller.selectPoint,
              ),
            },
          ),
        ],
      ),
    );
  }

  Future<void> _search(BuildContext context, MapController controller) async {
    final query = TextEditingController();
    List<ObserverLocation> results = const [];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Buscar localidad'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: query,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Ciudad o localidad',
                    helperText: 'La búsqueda usa Open-Meteo al solicitarla.',
                  ),
                  onSubmitted: (_) async {
                    final found = await controller.search(query.text);
                    if (context.mounted) setState(() => results = found);
                  },
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final location in results)
                        ListTile(
                          title: Text(location.label),
                          subtitle: Text(location.ianaTimeZone),
                          onTap: () async {
                            Navigator.pop(dialogContext);
                            await controller.selectLocation(location);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cerrar'),
            ),
            FilledButton(
              onPressed: () async {
                final found = await controller.search(query.text);
                if (context.mounted) setState(() => results = found);
              },
              child: const Text('Buscar'),
            ),
          ],
        ),
      ),
    );
    query.dispose();
  }

  Future<void> _save(
    BuildContext context,
    MapController controller,
    MapState state,
  ) async {
    final name = TextEditingController(text: state.selectedLabel);
    final note = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guardar lugar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: 'Nota opcional'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (accepted == true) {
      await controller.saveSelected(name: name.text, note: note.text);
    }
    name.dispose();
    note.dispose();
  }
}

class _ReadyMap extends StatelessWidget {
  const _ReadyMap({
    required this.state,
    required this.onTap,
    required this.onSave,
    required this.onCompare,
    required this.onRemove,
    required this.onLayerVisible,
    required this.onLayerOpacity,
    required this.onInspect,
    required this.onInspectSaved,
    required this.onSelectSaved,
    required this.onSetPrimary,
    required this.onSelectPoint,
  });

  final MapState state;
  final ValueChanged<MapPoint> onTap;
  final VoidCallback onSave;
  final Future<void> Function(SavedObservationPlace) onCompare;
  final Future<void> Function(String) onRemove;
  final ValueChanged<bool> onLayerVisible;
  final ValueChanged<double> onLayerOpacity;
  final Future<void> Function() onInspect;
  final Future<void> Function(SavedObservationPlace) onInspectSaved;
  final ValueChanged<SavedObservationPlace> onSelectSaved;
  final Future<void> Function(SavedObservationPlace) onSetPrimary;
  final ValueChanged<MapPoint> onSelectPoint;

  @override
  Widget build(BuildContext context) {
    final dataset = state.dataset!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final map = _MapCanvas(
          key: ValueKey(
            '${state.selectedPoint?.latitude}:${state.selectedPoint?.longitude}',
          ),
          dataset: dataset,
          state: state,
          onTap: onTap,
          onLayerVisible: onLayerVisible,
          onLayerOpacity: onLayerOpacity,
        );
        final details = _DetailsPanel(
          state: state,
          onSave: onSave,
          onCompare: onCompare,
          onRemove: onRemove,
          onInspect: onInspect,
          onInspectSaved: onInspectSaved,
          onSelectSaved: onSelectSaved,
          onSetPrimary: onSetPrimary,
          onSelectPoint: onSelectPoint,
        );
        if (wide) {
          return Row(
            children: [
              Expanded(flex: 3, child: map),
              SizedBox(width: 360, child: details),
            ],
          );
        }
        return Column(
          children: [
            Expanded(flex: 5, child: map),
            Expanded(flex: 4, child: details),
          ],
        );
      },
    );
  }
}

class _MapCanvas extends StatelessWidget {
  const _MapCanvas({
    super.key,
    required this.dataset,
    required this.state,
    required this.onTap,
    required this.onLayerVisible,
    required this.onLayerOpacity,
  });

  final MapDataset dataset;
  final MapState state;
  final ValueChanged<MapPoint> onTap;
  final ValueChanged<bool> onLayerVisible;
  final ValueChanged<double> onLayerOpacity;

  @override
  Widget build(BuildContext context) {
    final countryFeatures = dataset.countries
        .map(
          (country) => Feature<Polygon>(
            geometry: Polygon.from(
              country.rings.map(
                (ring) => ring.map(
                  (point) =>
                      Geographic(lon: point.longitude, lat: point.latitude),
                ),
              ),
            ),
          ),
        )
        .toList(growable: false);
    final layers = <Layer>[
      PolygonLayer(
        id: 'land',
        polygons: countryFeatures,
        color: const .literal(Color(0xFF142137)),
        outlineColor: const .literal(Color(0xFF52647A)),
      ),
      if (state.lightLayerVisible)
        for (final level in LightLevel.values)
          PolygonLayer(
            id: 'light-${level.name}',
            polygons: dataset.lightGrid.cells
                .where((cell) => classifyRadiance(cell.meanRadiance) == level)
                .map(_cellFeature)
                .toList(growable: false),
            color: .literal(_levelColor(level)),
            opacity: .literal(state.lightLayerOpacity),
            outlineColor: const .literal(Color(0x30263950)),
          ),
      if (state.savedPlaces.isNotEmpty)
        CircleLayer(
          id: 'saved-places',
          points: state.savedPlaces
              .map(
                (place) => Feature<Point>(
                  geometry: Point(
                    Geographic(
                      lon: place.point.longitude,
                      lat: place.point.latitude,
                    ),
                  ),
                ),
              )
              .toList(growable: false),
          color: const .literal(AstroColors.favorable),
          radius: const .literal(6),
        ),
      if (state.selectedPoint case final point?)
        CircleLayer(
          id: 'selected-point',
          points: [
            Feature<Point>(
              geometry: Point(
                Geographic(lon: point.longitude, lat: point.latitude),
              ),
            ),
          ],
          color: const .literal(AstroColors.textPrimary),
          radius: const .literal(7),
          strokeColor: const .literal(AstroColors.navigation),
          strokeWidth: const .literal(3),
        ),
    ];
    return Semantics(
      label: 'Mapa interactivo de radiancia nocturna en México. Toca una celda para inspeccionarla.',
      child: Stack(
        children: [
          MapLibreMap(
            options: MapOptions(
              style: const MapStyle.json(MapsScreen._blankStyle),
              initCamera: .position(
                center: Geographic(
                  lon: state.selectedPoint?.longitude ?? -102.5,
                  lat: state.selectedPoint?.latitude ?? 23.6,
                ),
                zoom: 3.5,
              ),
              minZoom: 2.5,
              maxZoom: 10,
              loadColor: AstroColors.space,
            ),
            layers: layers,
            onClick: (event) =>
                onTap(MapPoint(event.point.lat, event.point.lon)),
            children: const [
              MapControlButtons(
                backgroundColor: Color(0xDD142137),
                iconColor: AstroColors.textPrimary,
              ),
              MapScalebar(
                backgroundColor: Color(0xCC142137),
                lineColor: AstroColors.textPrimary,
                textStyle: TextStyle(
                  color: AstroColors.textPrimary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Positioned(left: 8, top: 8, child: _AttributionBadge()),
          Positioned(
            right: 8,
            top: 8,
            child: _LayerControl(
              visible: state.lightLayerVisible,
              opacity: state.lightLayerOpacity,
              onVisible: onLayerVisible,
              onOpacity: onLayerOpacity,
            ),
          ),
          if (state.lightLayerVisible)
            const Positioned(left: 8, bottom: 42, child: _LightLegend()),
        ],
      ),
    );
  }

  static Feature<Polygon> _cellFeature(LightCell cell) => Feature<Polygon>(
    geometry: Polygon.from([
      [
        Geographic(lon: cell.west, lat: cell.south),
        Geographic(lon: cell.west + cell.sizeDegrees, lat: cell.south),
        Geographic(
          lon: cell.west + cell.sizeDegrees,
          lat: cell.south + cell.sizeDegrees,
        ),
        Geographic(lon: cell.west, lat: cell.south + cell.sizeDegrees),
        Geographic(lon: cell.west, lat: cell.south),
      ],
    ]),
  );
}

class _AttributionBadge extends StatelessWidget {
  const _AttributionBadge();

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 270),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color: AstroColors.space.withValues(alpha: .88),
      border: Border.all(color: AstroColors.outline),
    ),
    child: const Text(
      'EOG VIIRS VNL V2.2 (CC BY 4.0) · Natural Earth · MapLibre',
      style: TextStyle(fontSize: 10, color: AstroColors.textPrimary),
    ),
  );
}

class _LayerControl extends StatelessWidget {
  const _LayerControl({
    required this.visible,
    required this.opacity,
    required this.onVisible,
    required this.onOpacity,
  });

  final bool visible;
  final double opacity;
  final ValueChanged<bool> onVisible;
  final ValueChanged<double> onOpacity;

  @override
  Widget build(BuildContext context) => Card(
    child: SizedBox(
      width: 190,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(child: Text('Luces 2024')),
                Switch(value: visible, onChanged: onVisible),
              ],
            ),
            if (visible)
              Slider(
                value: opacity,
                min: .2,
                divisions: 8,
                label: '${(opacity * 100).round()}%',
                onChanged: onOpacity,
                semanticFormatterCallback: (value) =>
                    'Opacidad ${(value * 100).round()} por ciento',
              ),
          ],
        ),
      ),
    ),
  );
}

class _LightLegend extends StatelessWidget {
  const _LightLegend();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AstroColors.space.withValues(alpha: .9),
      border: Border.all(color: AstroColors.outline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Radiancia relativa', style: TextStyle(fontSize: 11)),
        for (final entry in const [
          (LightLevel.veryLow, '< 0.15'),
          (LightLevel.low, '0.15–0.5'),
          (LightLevel.moderate, '0.5–2'),
          (LightLevel.high, '2–8'),
          (LightLevel.veryHigh, '≥ 8'),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 10, height: 10, color: _levelColor(entry.$1)),
              const SizedBox(width: 5),
              Text(
                '${entry.$2} nW/cm²/sr',
                style: const TextStyle(fontSize: 10),
              ),
            ],
          ),
        const Text(
          'Categorías relativas de radiancia',
          style: TextStyle(fontSize: 9),
        ),
      ],
    ),
  );
}

class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel({
    required this.state,
    required this.onSave,
    required this.onCompare,
    required this.onRemove,
    required this.onInspect,
    required this.onInspectSaved,
    required this.onSelectSaved,
    required this.onSetPrimary,
    required this.onSelectPoint,
  });

  final MapState state;
  final VoidCallback onSave;
  final Future<void> Function(SavedObservationPlace) onCompare;
  final Future<void> Function(String) onRemove;
  final Future<void> Function() onInspect;
  final Future<void> Function(SavedObservationPlace) onInspectSaved;
  final ValueChanged<SavedObservationPlace> onSelectSaved;
  final Future<void> Function(SavedObservationPlace) onSetPrimary;
  final ValueChanged<MapPoint> onSelectPoint;

  @override
  Widget build(BuildContext context) {
    final point = state.selectedPoint!;
    final cell = state.selectedCell;
    final location = state.selectedLocation;
    final conditions = location == null ? null : state.conditions[location.id];
    final astronomy = location == null ? null : state.astronomy[location.id];
    final selectedPlaces = state.savedPlaces
        .where((place) => state.compareIds.contains(place.id))
        .toList(growable: false);
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(
            state.selectedLabel ?? 'Punto',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            '${point.latitude.toStringAsFixed(3)}°, ${point.longitude.toStringAsFixed(3)}° · coordenadas aproximadas',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: cell == null
                  ? const Text(
                      'Sin cobertura de la capa regional. Desconocido no significa cero.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Radiancia nocturna media de celda'),
                        const SizedBox(height: 6),
                        Text(
                          '${cell.meanRadiance.toStringAsFixed(3)} nW/cm²/sr',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          'EOG VNL 2024 · celda de análisis 1° (~111 km). Fuente subyacente 15″; no es una medición directa del cielo en este punto.',
                        ),
                      ],
                    ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Condiciones actuales del contexto'),
                  const SizedBox(height: 6),
                  Text(_weatherLabel(conditions)),
                  Text(
                    location?.elevationMeters == null
                        ? 'Elevación: no disponible'
                        : 'Elevación: ${location!.elevationMeters!.round()} m (Open-Meteo)',
                  ),
                  const Text(
                    'Astronomía local: disponible al elegir una localidad con zona IANA. La radiancia no incluye nubosidad, Luna, relieve, acceso ni seguridad.',
                  ),
                ],
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: onInspect,
            icon: const Icon(Icons.cloud_outlined),
            label: const Text('Consultar clima y astronomía'),
          ),
          if (astronomy != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: _AstronomyDetails(value: astronomy),
              ),
            ),
          if (location != null)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.blur_circular, size: 18),
                  label: const Text('Explorar cielo'),
                  onPressed: () => _openSky(context, location),
                ),
                ActionChip(
                  avatar: const Icon(Icons.calendar_month, size: 18),
                  label: const Text('Calendario'),
                  onPressed: () => context.go('/eventos'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.cloud_outlined, size: 18),
                  label: const Text('Pronóstico'),
                  onPressed: () => context.push('/pronostico'),
                ),
              ],
            ),
          FilledButton.icon(
            onPressed: onSave,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Guardar lugar'),
          ),
          const SizedBox(height: 18),
          Text(
            'Lugares guardados',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (state.savedPlaces.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Todavía no hay lugares guardados en este dispositivo.',
              ),
            ),
          for (final place in state.savedPlaces)
            Card(
              child: ListTile(
                title: Text(place.name),
                subtitle: Text(
                  '${place.point.latitude.toStringAsFixed(2)}°, ${place.point.longitude.toStringAsFixed(2)}°${place.note == null ? '' : ' · ${place.note}'}',
                ),
                leading: Checkbox(
                  value: state.compareIds.contains(place.id),
                  onChanged: (_) => onCompare(place),
                  semanticLabel: 'Incluir ${place.name} en comparación',
                ),
                trailing: PopupMenuButton<String>(
                  tooltip: 'Acciones para ${place.name}',
                  onSelected: (value) {
                    if (value == 'inspect') onInspectSaved(place);
                    if (value == 'primary') onSetPrimary(place);
                    if (value == 'delete') onRemove(place.id);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'inspect',
                      child: Text('Consultar condiciones'),
                    ),
                    PopupMenuItem(
                      value: 'primary',
                      enabled: place.ianaTimeZone != null,
                      child: const Text('Usar como ubicación principal'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Eliminar'),
                    ),
                  ],
                ),
                onTap: () => onSelectSaved(place),
                onLongPress: () => onInspectSaved(place),
              ),
            ),
          if (state.savedPlaces.isNotEmpty)
            const Text(
              'Toca un lugar para seleccionarlo. Solo los lugares con zona horaria confirmada pueden hacerse ubicación principal.',
            ),
          if (selectedPlaces.length >= 2) ...[
            const SizedBox(height: 16),
            Text('Comparación', style: Theme.of(context).textTheme.titleMedium),
            const Text(
              'Valores de la misma capa anual y pronósticos consultados por separado. No es una recomendación de acceso ni seguridad.',
            ),
            for (final place in selectedPlaces)
              _ComparisonRow(
                place: place,
                cell: state.dataset!.lightGrid.cellAt(place.point),
                conditions: state.conditions['saved-${place.id}'],
                astronomy: state.astronomy['saved-${place.id}'],
                distanceKm: selectedPlaces.first.point.distanceKilometersTo(
                  place.point,
                ),
              ),
          ],
          const SizedBox(height: 16),
          Text(
            'Zonas potenciales de menor radiancia',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Text(
            'Exploración relativa de la capa anual; no evalúa acceso, propiedad, relieve ni seguridad.',
          ),
          for (final candidate in _potentialCells(state))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.dark_mode_outlined),
              title: Text(
                '${candidate.meanRadiance.toStringAsFixed(3)} nW/cm²/sr',
              ),
              subtitle: Text(
                'Celda ${candidate.center.latitude.toStringAsFixed(1)}°, ${candidate.center.longitude.toStringAsFixed(1)}° · ${point.distanceKilometersTo(candidate.center).round()} km',
              ),
              onTap: () => onSelectPoint(candidate.center),
            ),
          const SizedBox(height: 16),
          const Text(
            'Aviso: una zona oscura en el mapa no implica acceso público, camino transitable, clima favorable ni condiciones seguras. Verifica permisos, propiedad, terreno y pronósticos antes de desplazarte.',
          ),
          const SizedBox(height: 12),
          const Text(
            'This product was made utilizing VIIRS Nighttime Lights (VNL V2.2) data produced by the Earth Observation Group, Payne Institute for Public Policy, Colorado School of Mines. Regional 1° aggregation by Astravela.',
            style: TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  static String _weatherLabel(PlaceConditions? conditions) {
    final hour = conditions?.hour;
    if (hour == null) return 'Pronóstico: no disponible para este punto';
    final freshness = switch (conditions!.result.freshness) {
      WeatherFreshness.live => 'en vivo',
      WeatherFreshness.cached => 'en caché',
      WeatherFreshness.stale => 'desactualizado',
    };
    return 'Open-Meteo $freshness · nubes ${hour.cloudCoverPercent?.round() ?? '?'}% · viento ${hour.windSpeedKph?.toStringAsFixed(0) ?? '?'} km/h';
  }

  static List<LightCell> _potentialCells(MapState state) {
    final point = state.selectedPoint!;
    final cells =
        state.dataset!.lightGrid.cells
            .where((cell) => cell.meanRadiance > 0)
            .toList()
          ..sort((left, right) {
            final byRadiance = left.meanRadiance.compareTo(right.meanRadiance);
            if (byRadiance != 0) return byRadiance;
            return point
                .distanceKilometersTo(left.center)
                .compareTo(point.distanceKilometersTo(right.center));
          });
    return cells.take(5).toList(growable: false);
  }

  static void _openSky(BuildContext context, ObserverLocation location) {
    context.go(
      Uri(
        path: '/cielo',
        queryParameters: {
          'virtualLat': '${location.latitudeDegrees}',
          'virtualLon': '${location.longitudeDegrees}',
          'virtualName': location.label,
          'virtualTz': location.ianaTimeZone,
          if (location.elevationMeters != null)
            'virtualElevation': '${location.elevationMeters}',
        },
      ).toString(),
    );
  }
}

class _AstronomyDetails extends StatelessWidget {
  const _AstronomyDetails({required this.value});

  final PlaceAstronomy value;

  @override
  Widget build(BuildContext context) {
    final darknessMinutes = value.twilight.astronomicalDarkness.fold<int>(
      0,
      (total, interval) => total + interval.duration.inMinutes,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Astronomía calculada',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text('Amanecer: ${_utc(value.twilight.sunriseUtc)} UTC'),
        Text('Atardecer: ${_utc(value.twilight.sunsetUtc)} UTC'),
        Text(
          'Oscuridad astronómica: ${darknessMinutes ~/ 60} h ${darknessMinutes % 60} min',
        ),
        Text(
          'Luna iluminada: ${(value.lunarIllumination.fraction * 100).round()}% · salida ${_utc(value.moonRiseSet.riseUtc)} UTC · puesta ${_utc(value.moonRiseSet.setUtc)} UTC',
        ),
        Text(
          'Planetas sobre el horizonte ahora: ${value.planetsAboveHorizon} de 7',
        ),
        const Text(
          'Meeus/VSOP87 local; geometría educativa sin horizonte de terreno.',
        ),
      ],
    );
  }

  static String _utc(DateTime? value) => value == null
      ? 'no disponible'
      : '${value.toUtc().hour.toString().padLeft(2, '0')}:${value.toUtc().minute.toString().padLeft(2, '0')}';
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.place,
    required this.cell,
    required this.conditions,
    required this.astronomy,
    required this.distanceKm,
  });

  final SavedObservationPlace place;
  final LightCell? cell;
  final PlaceConditions? conditions;
  final PlaceAstronomy? astronomy;
  final double distanceKm;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(place.name, style: Theme.of(context).textTheme.titleMedium),
          Text(
            cell == null
                ? 'Radiancia: sin cobertura'
                : 'Radiancia media: ${cell!.meanRadiance.toStringAsFixed(3)} nW/cm²/sr',
          ),
          Text('Distancia desde el primer lugar: ${distanceKm.round()} km'),
          Text(_DetailsPanel._weatherLabel(conditions)),
          if (conditions?.hour case final hour?)
            Text(
              'Humedad ${hour.relativeHumidityPercent?.round() ?? '?'}% · temperatura ${hour.temperatureCelsius?.toStringAsFixed(1) ?? '?'} °C',
            ),
          if (astronomy != null)
            Text(
              'Luna ${(astronomy!.lunarIllumination.fraction * 100).round()}% · ${astronomy!.planetsAboveHorizon} planetas sobre el horizonte',
            ),
          Text(
            place.elevationMeters == null
                ? 'Elevación: no disponible'
                : 'Elevación: ${place.elevationMeters!.round()} m',
          ),
        ],
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.retry});

  final String message;
  final Future<void> Function() retry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.map_outlined, size: 48),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: retry, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}

Color _levelColor(LightLevel level) => switch (level) {
  LightLevel.veryLow => const Color(0xFF1D2A5C),
  LightLevel.low => const Color(0xFF265998),
  LightLevel.moderate => const Color(0xFF62A9A0),
  LightLevel.high => const Color(0xFFE2B95F),
  LightLevel.veryHigh => const Color(0xFFF06B58),
};
