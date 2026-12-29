import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre/maplibre.dart' hide MapController;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/time/local_time_service.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/instrument_components.dart';
import '../application/nasa_controller.dart';
import '../domain/space_models.dart';

class ApodDetailScreen extends ConsumerWidget {
  const ApodDetailScreen({required this.dateId, super.key});

  final String dateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = _findApod(
      ref.watch(nasaControllerProvider).apodItems,
      dateId,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('NASA APOD')),
      body: entry == null
          ? const AvailabilityBand(
              title: 'Publicación no disponible',
              message: 'Vuelve a NASA y carga el archivo antes de abrir este enlace.',
              icon: Icons.image_not_supported_outlined,
            )
          : ListView(
              children: [
                if (entry.mediaType == ApodMediaType.image &&
                    entry.mediaUrl != null)
                  _ApodViewer(entry: entry)
                else
                  AvailabilityBand(
                    title: _mediaName(entry.mediaType),
                    message: 'Este medio no se incrusta ni reproduce automáticamente. Usa el enlace original de NASA Science.',
                    icon: Icons.open_in_new,
                  ),
                EditorialBand(
                  eyebrow: '${_date(entry.date)} · ORIGINAL EN INGLÉS',
                  title: entry.title,
                  subtitle: entry.explanation,
                ),
                _DetailBlock(
                  title: 'DERECHOS Y CRÉDITOS',
                  lines: [
                    'Crédito: ${entry.credit ?? 'No especificado por el feed'}',
                    'Copyright: ${entry.copyright ?? 'No marcado en el feed; no implica dominio público'}',
                    'NASA puede publicar material de terceros. Consulta la publicación original antes de reutilizar el recurso.',
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => _openExternal(entry.permalink),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Abrir publicación original'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class IssDetailScreen extends ConsumerWidget {
  const IssDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(nasaControllerProvider).iss;
    return Scaffold(
      appBar: AppBar(title: const Text('ISS · Órbita estimada')),
      body: snapshot == null
          ? const AvailabilityBand(
              title: 'ISS no disponible',
              message: 'Vuelve a NASA y carga elementos orbitales válidos antes de abrir la trayectoria.',
              icon: Icons.satellite_alt_outlined,
            )
          : ListView(
              children: [
                SizedBox(height: 390, child: _IssMap(snapshot: snapshot)),
                EditorialBand(
                  eyebrow: 'CELESTRAK GP/OMM · SGP4 LOCAL',
                  title:
                      '${_latitude(snapshot.position.latitudeDegrees)} · ${_longitude(snapshot.position.longitudeDegrees)}',
                  subtitle:
                      'Posición propagada para ${_dateTimeUtc(snapshot.calculatedAtUtc)}. No es telemetría medida en directo.',
                ),
                _DetailBlock(
                  title: 'ELEMENTOS ORBITALES',
                  lines: [
                    '${snapshot.elements.objectName} · NORAD ${snapshot.elements.noradCatalogId}',
                    'Época: ${_dateTimeUtc(snapshot.elements.epochUtc)}',
                    'Antigüedad: ${_age(snapshot.elements.ageAt(snapshot.calculatedAtUtc))}',
                    'TEME · UTC · SGP4/WGS-72; subpunto y observador WGS-84',
                  ],
                ),
                const InstrumentSectionHeader(
                  title: 'Próximos pasos sobre la localidad',
                ),
                if (snapshot.observerLabel == null)
                  const AvailabilityBand(
                    title: 'Falta una localidad seleccionada',
                    message: 'La órbita global está disponible, pero los pasos requieren un observador confirmado.',
                    icon: Icons.location_off_outlined,
                  )
                else if (snapshot.passes.isEmpty)
                  const AvailabilityBand(
                    title: 'Sin pasos completos en la ventana válida',
                    message: 'No se encontraron cruces completos del horizonte geométrico en la ventana calculada.',
                    icon: Icons.horizontal_rule,
                  )
                else
                  ...snapshot.passes.map(
                    (pass) => _PassRow(
                      pass: pass,
                      locality: snapshot.observerLabel!,
                      timeZone: snapshot.observerTimeZone!,
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    '“Potencialmente visible” significa observador en oscuridad civil y satélite iluminado según geometría local. No incluye nubes, terreno, extinción atmosférica ni brillo aparente. No se crean alertas ISS en esta fase.',
                  ),
                ),
              ],
            ),
    );
  }
}

class NeoDetailScreen extends ConsumerWidget {
  const NeoDetailScreen({required this.designation, super.key});

  final String designation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nasaControllerProvider);
    final item = _findNeo(state.neo?.approaches ?? const [], designation);
    return Scaffold(
      appBar: AppBar(title: const Text('Acercamiento NEO')),
      body: item == null
          ? const AvailabilityBand(
              title: 'Objeto no disponible',
              message: 'Vuelve a NASA y carga el catálogo antes de abrir este detalle.',
              icon: Icons.scatter_plot_outlined,
            )
          : ListView(
              children: [
                EditorialBand(
                  eyebrow: 'NASA/JPL SBDB CAD ${state.neo?.apiVersion ?? ''}',
                  title: item.fullName ?? item.designation,
                  subtitle:
                      '${item.closeApproachTdb} TDB · órbita de solución ${item.orbitId}',
                ),
                _MetricGrid(
                  metrics: [
                    (
                      'DISTANCIA NOMINAL',
                      '${item.distanceKilometers.toStringAsFixed(0)} km',
                      '${item.lunarDistances.toStringAsFixed(3)} LD',
                    ),
                    (
                      'VELOCIDAD RELATIVA',
                      '${item.relativeVelocityKilometersPerSecond.toStringAsFixed(2)} km/s',
                      'respecto a la Tierra',
                    ),
                    (
                      'DIÁMETRO',
                      item.diameterKilometers == null
                          ? '—'
                          : '${item.diameterKilometers!.toStringAsFixed(3)} km',
                      item.diameterKilometers == null
                          ? 'No proporcionado por JPL'
                          : 'σ ${item.diameterSigmaKilometers?.toStringAsFixed(3) ?? '—'} km',
                    ),
                    (
                      'MAGNITUD H',
                      item.absoluteMagnitude?.toStringAsFixed(2) ?? '—',
                      'No es magnitud aparente',
                    ),
                  ],
                ),
                _DetailBlock(
                  title: 'INCERTIDUMBRE DISPONIBLE',
                  lines: [
                    'Distancia mínima 3σ: ${(item.minimumDistanceAu * NeoApproach.astronomicalUnitKilometers).toStringAsFixed(0)} km',
                    'Distancia máxima 3σ: ${(item.maximumDistanceAu * NeoApproach.astronomicalUnitKilometers).toStringAsFixed(0)} km',
                    'Tiempo de acercamiento 3σ: ${item.timeUncertainty3Sigma}',
                    'Instante y calendario proporcionados por JPL en escala TDB.',
                  ],
                ),
                const AvailabilityBand(
                  title: 'Acercamiento no es impacto',
                  message: 'Esta ficha no evalúa probabilidad de impacto ni visibilidad desde la Tierra. La distancia relativa por sí sola no clasifica un objeto como peligroso.',
                  icon: Icons.info_outline,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => _openExternal(
                        Uri.parse('https://ssd-api.jpl.nasa.gov/doc/cad.html'),
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Ver documentación de la fuente'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ApodViewer extends StatelessWidget {
  const _ApodViewer({required this.entry});

  final ApodEntry entry;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    final image = CachedNetworkImage(
      imageUrl: entry.mediaUrl.toString(),
      cacheKey: 'apod-${entry.stableId}',
      fit: BoxFit.contain,
      memCacheWidth: 1800,
      placeholder: (context, _) => const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Cargando imagen APOD',
        ),
      ),
      errorWidget: (context, _, _) => const AvailabilityBand(
        title: 'Imagen no disponible',
        message: 'La publicación y sus metadatos siguen disponibles.',
        icon: Icons.broken_image_outlined,
      ),
    );
    return Semantics(
      label:
          '${entry.altText ?? entry.title}. Visor ampliable con gesto de pinza.',
      image: true,
      child: SizedBox(
        height: 430,
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 6,
          child: Center(
            child: tokens.redMode
                ? ClipRect(
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        tokens.brass,
                        BlendMode.color,
                      ),
                      child: image,
                    ),
                  )
                : image,
          ),
        ),
      ),
    );
  }
}

final _earthGeometryProvider = FutureProvider<Object?>(
  (ref) async => jsonDecode(
    await rootBundle.loadString('assets/maps/natural_earth_world_110m.geojson'),
  ),
);

class _IssMap extends ConsumerWidget {
  const _IssMap({required this.snapshot});

  final IssSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = AstravelaTokens.of(context);
    final geometry = ref.watch(_earthGeometryProvider);
    if (geometry.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (geometry.hasError) {
      return const AvailabilityBand(
        title: 'Mapa no disponible',
        message: 'No fue posible leer la cartografía local.',
        icon: Icons.map_outlined,
      );
    }
    String color(Color value) =>
        '#${value.toARGB32().toRadixString(16).substring(2)}';
    final style = jsonEncode({
      'version': 8,
      'sources': {
        'earth': {'type': 'geojson', 'data': geometry.value},
      },
      'layers': [
        {
          'id': 'background',
          'type': 'background',
          'paint': {'background-color': color(tokens.surface)},
        },
        {
          'id': 'land',
          'type': 'fill',
          'source': 'earth',
          'paint': {
            'fill-color': color(tokens.bandB),
            'fill-outline-color': color(tokens.muted),
          },
        },
      ],
    });
    final trackSegments = _trackSegments(snapshot.track);
    return Semantics(
      label: 'Mapa terrestre MapLibre con posición y trayectoria propagada de la Estación Espacial Internacional.',
      child: Stack(
        children: [
          MapLibreMap(
            options: MapOptions(
              style: MapStyle.json(style),
              initCamera: .position(
                center: Geographic(
                  lon: snapshot.position.longitudeDegrees,
                  lat: snapshot.position.latitudeDegrees,
                ),
                zoom: 1.4,
              ),
              minZoom: 0.5,
              maxZoom: 7,
              loadColor: tokens.surface,
            ),
            layers: [
              PolylineLayer(
                id: 'earth-grid',
                polylines: _graticule(),
                color: .literal(tokens.outline),
                width: const .literal(1),
              ),
              PolylineLayer(
                id: 'iss-track',
                polylines: trackSegments,
                color: .literal(tokens.brass),
                width: const .literal(2.5),
              ),
              CircleLayer(
                id: 'iss-position',
                points: [
                  Feature<Point>(
                    geometry: Point(
                      Geographic(
                        lon: snapshot.position.longitudeDegrees,
                        lat: snapshot.position.latitudeDegrees,
                      ),
                    ),
                  ),
                ],
                color: .literal(tokens.info),
                radius: const .literal(7),
                strokeColor: .literal(tokens.text),
                strokeWidth: const .literal(2),
              ),
            ],
            children: [
              MapControlButtons(
                backgroundColor: tokens.bandB,
                iconColor: tokens.text,
              ),
            ],
          ),
          Positioned(
            left: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(8),
              color: tokens.bandA.withValues(alpha: .9),
              child: const Text('NATURAL EARTH · MAPLIBRE · SGP4'),
            ),
          ),
        ],
      ),
    );
  }

  static List<Feature<LineString>> _trackSegments(List<IssTrackPoint> track) {
    final segments = <List<Geographic>>[[]];
    for (var index = 0; index < track.length; index++) {
      final point = track[index];
      if (index > 0 &&
          (point.longitudeDegrees - track[index - 1].longitudeDegrees).abs() >
              180) {
        segments.add([]);
      }
      segments.last.add(
        Geographic(lon: point.longitudeDegrees, lat: point.latitudeDegrees),
      );
    }
    return segments
        .where((segment) => segment.length >= 2)
        .map(
          (segment) => Feature<LineString>(geometry: LineString.from(segment)),
        )
        .toList(growable: false);
  }

  static List<Feature<LineString>> _graticule() {
    final result = <Feature<LineString>>[];
    for (var latitude = -60; latitude <= 60; latitude += 30) {
      result.add(
        Feature<LineString>(
          geometry: LineString.from([
            Geographic(lon: -180, lat: latitude.toDouble()),
            Geographic(lon: 180, lat: latitude.toDouble()),
          ]),
        ),
      );
    }
    for (var longitude = -150; longitude <= 150; longitude += 30) {
      result.add(
        Feature<LineString>(
          geometry: LineString.from([
            Geographic(lon: longitude.toDouble(), lat: -85),
            Geographic(lon: longitude.toDouble(), lat: 85),
          ]),
        ),
      );
    }
    return result;
  }
}

class _PassRow extends StatelessWidget {
  const _PassRow({
    required this.pass,
    required this.locality,
    required this.timeZone,
  });

  final IssPassPrediction pass;
  final String locality;
  final String timeZone;

  @override
  Widget build(BuildContext context) {
    final localTime = LocalTimeService();
    final tokens = AstravelaTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bandA,
        border: Border(bottom: BorderSide(color: tokens.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  localTime.formatDateTime(pass.riseUtc, timeZone),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: Text(
                  pass.potentiallyVisible
                      ? 'POTENCIALMENTE VISIBLE'
                      : 'SOBRE EL HORIZONTE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: pass.potentiallyVisible ? tokens.info : tokens.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$locality · azimut ${pass.riseAzimuthDegrees.toStringAsFixed(0)}° · máxima ${pass.maximumElevationDegrees.toStringAsFixed(1)}° · ${pass.duration.inMinutes} min',
          ),
          Text(
            'Inicio ${_dateTimeUtc(pass.riseUtc)} · máximo ${_time(pass.culminationUtc)} UTC · fin ${_time(pass.setUtc)} UTC',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.metrics});

  final List<(String, String, String)> metrics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = scale > 1.3 || constraints.maxWidth < 330 ? 1 : 2;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent: scale > 1.3 ? 148 : 120,
        ),
        itemCount: metrics.length,
        itemBuilder: (context, index) => InstrumentMetric(
          label: metrics[index].$1,
          value: metrics[index].$2,
          note: metrics[index].$3,
        ),
      );
    },
  );
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bandB,
        border: Border.symmetric(horizontal: BorderSide(color: tokens.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 8),
          for (final line in lines) ...[Text(line), const SizedBox(height: 6)],
        ],
      ),
    );
  }
}

Future<void> _openExternal(Uri uri) async {
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

ApodEntry? _findApod(List<ApodEntry> items, String id) {
  for (final item in items) {
    if (item.stableId == id) return item;
  }
  return null;
}

NeoApproach? _findNeo(List<NeoApproach> items, String designation) {
  for (final item in items) {
    if (item.designation == designation) return item;
  }
  return null;
}

String _mediaName(ApodMediaType value) => switch (value) {
  ApodMediaType.image => 'Imagen',
  ApodMediaType.video => 'Video',
  ApodMediaType.iframe => 'Contenido interactivo',
  ApodMediaType.other => 'Otro medio',
};

String _date(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

String _time(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

String _dateTimeUtc(DateTime value) => '${_date(value)} ${_time(value)} UTC';

String _latitude(double value) =>
    '${value.abs().toStringAsFixed(2)}° ${value >= 0 ? 'N' : 'S'}';

String _longitude(double value) =>
    '${value.abs().toStringAsFixed(2)}° ${value >= 0 ? 'E' : 'O'}';

String _age(Duration value) {
  if (value.inHours < 1) return '${value.inMinutes} min';
  if (value.inDays < 1) return '${value.inHours} h';
  return '${value.inDays} d';
}
