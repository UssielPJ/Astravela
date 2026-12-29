import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/instrument_components.dart';
import '../application/nasa_controller.dart';
import '../domain/space_models.dart';

class NasaScreen extends ConsumerWidget {
  const NasaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nasaControllerProvider);
    final controller = ref.read(nasaControllerProvider.notifier);
    final loading = state.status == NasaLoadStatus.loading;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          key: const Key('nasa-scroll'),
          slivers: [
            SliverToBoxAdapter(
              child: InstrumentHeader(
                label: 'FUENTES CIENTÍFICAS ESPACIALES',
                title: 'NASA y órbita terrestre',
                trailing: IconButton(
                  key: const Key('nasa-refresh'),
                  tooltip: state.hasAnyData
                      ? 'Actualizar fuentes'
                      : 'Cargar fuentes',
                  onPressed: loading
                      ? null
                      : () =>
                            controller.loadAll(forceRefresh: state.hasAnyData),
                  icon: Icon(state.hasAnyData ? Icons.refresh : Icons.download),
                ),
              ),
            ),
            if (loading)
              const SliverToBoxAdapter(
                child: LinearProgressIndicator(
                  semanticsLabel: 'Consultando fuentes científicas',
                ),
              ),
            if (state.status == NasaLoadStatus.idle)
              SliverToBoxAdapter(
                child: _InitialState(onLoad: controller.loadAll),
              )
            else ...[
              SliverToBoxAdapter(
                child: _ApodSection(
                  state: state,
                  onLoadMore: controller.loadMoreApod,
                ),
              ),
              SliverToBoxAdapter(child: _IssSection(state: state)),
              SliverToBoxAdapter(child: _NeoSection(state: state)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'APOD: NASA Science · ISS: CelesTrak GP/OMM + propagación SGP4 local · NEO: NASA/JPL SBDB CAD. Las posiciones ISS son estimaciones orbitales, no telemetría medida. Acercamiento NEO no significa visibilidad ni riesgo de impacto.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InitialState extends StatelessWidget {
  const _InitialState({required this.onLoad});

  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const EditorialBand(
        eyebrow: 'ACTUALIZACIÓN EXPLÍCITA',
        title: 'Datos científicos bajo demanda',
        subtitle: 'Abrir esta pestaña no consulta proveedores. Carga APOD, elementos orbitales de la ISS y próximos acercamientos NEO solo cuando lo solicites.',
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton.icon(
            key: const Key('nasa-load'),
            onPressed: onLoad,
            icon: const Icon(Icons.download_outlined),
            label: const Text('Cargar fuentes'),
          ),
        ),
      ),
      const AvailabilityBand(
        title: 'Privacidad y caché local',
        message: 'La consulta no envía tu ubicación a NASA, JPL ni CelesTrak. La localidad se usa solo en el dispositivo para calcular pasos de la ISS.',
        icon: Icons.privacy_tip_outlined,
      ),
    ],
  );
}

class _ApodSection extends StatelessWidget {
  const _ApodSection({required this.state, required this.onLoadMore});

  final NasaState state;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.apodItems.isEmpty) {
      return Column(
        children: [
          const InstrumentSectionHeader(title: 'Imagen astronómica del día'),
          AvailabilityBand(
            key: const Key('apod-unavailable'),
            title: 'APOD no disponible',
            message:
                state.apodError ?? 'NASA Science no devolvió publicaciones.',
            icon: Icons.image_not_supported_outlined,
          ),
        ],
      );
    }
    final current = state.apodItems.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SourceStrip(
          title: 'NASA APOD · ${_date(current.date)}',
          freshness: state.apodFreshness,
        ),
        if (current.mediaType == ApodMediaType.image &&
            current.mediaUrl != null)
          _ApodImage(entry: current, height: 230)
        else
          AvailabilityBand(
            title: _mediaLabel(current.mediaType),
            message: 'Este APOD no es una imagen estática. Abre el detalle para acceder a la publicación original.',
            icon: Icons.play_circle_outline,
          ),
        InkWell(
          key: const Key('apod-current'),
          onTap: () => context.push('/nasa/apod/${current.stableId}'),
          child: EditorialBand(
            eyebrow: 'CONTENIDO ORIGINAL EN INGLÉS',
            title: current.title,
            subtitle: _summary(current.explanation),
          ),
        ),
        if (current.credit != null || current.copyright != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text(
              'Crédito: ${current.credit ?? current.copyright}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        if (state.apodError != null)
          _InlineWarning(message: 'APOD en caché: ${state.apodError}'),
        const InstrumentSectionHeader(title: 'Archivo APOD reciente'),
        ...state.apodItems
            .skip(1)
            .take(5)
            .map(
              (entry) => _ArchiveRow(
                entry: entry,
                onTap: () => context.push('/nasa/apod/${entry.stableId}'),
              ),
            ),
        if (state.canLoadMoreApod)
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton(
              onPressed: onLoadMore,
              child: Text(
                state.loadingMoreApod
                    ? 'Cargando…'
                    : 'Explorar publicaciones anteriores',
              ),
            ),
          ),
      ],
    );
  }
}

class _IssSection extends StatelessWidget {
  const _IssSection({required this.state});

  final NasaState state;

  @override
  Widget build(BuildContext context) {
    final snapshot = state.iss;
    if (snapshot == null) {
      return Column(
        children: [
          const InstrumentSectionHeader(
            title: 'Estación espacial internacional',
          ),
          AvailabilityBand(
            key: const Key('iss-unavailable'),
            title: 'Órbita ISS no disponible',
            message: state.issError ?? 'No hay elementos orbitales validados.',
            icon: Icons.satellite_alt_outlined,
          ),
        ],
      );
    }
    final point = snapshot.position;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SourceStrip(
          title: 'ISS · ZARYA · NORAD 25544',
          freshness: state.issFreshness,
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final columns = scale > 1.3 || constraints.maxWidth < 330 ? 1 : 2;
            final metrics = [
              ('LATITUD', _latitude(point.latitudeDegrees)),
              ('LONGITUD', _longitude(point.longitudeDegrees)),
              ('ALTITUD', '${point.altitudeKilometers.toStringAsFixed(1)} km'),
              (
                'VELOCIDAD',
                '${snapshot.speedKilometersPerHour.toStringAsFixed(0)} km/h',
              ),
            ];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisExtent: scale > 1.3 ? 132 : 108,
              ),
              itemCount: metrics.length,
              itemBuilder: (context, index) => InstrumentMetric(
                label: metrics[index].$1,
                value: metrics[index].$2,
                note:
                    'Estimación SGP4 · ${_time(snapshot.calculatedAtUtc)} UTC',
              ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Elementos: ${_dateTimeUtc(snapshot.elements.epochUtc)} · antigüedad ${_age(snapshot.elements.ageAt(snapshot.calculatedAtUtc))}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('iss-detail'),
                onPressed: () => context.push('/nasa/iss'),
                icon: const Icon(Icons.public),
                label: const Text('Ver trayectoria y pasos'),
              ),
            ],
          ),
        ),
        if (state.issError != null)
          _InlineWarning(message: 'ISS en caché: ${state.issError}'),
      ],
    );
  }
}

class _NeoSection extends StatelessWidget {
  const _NeoSection({required this.state});

  final NasaState state;

  @override
  Widget build(BuildContext context) {
    final catalog = state.neo;
    if (catalog == null) {
      return Column(
        children: [
          const InstrumentSectionHeader(title: 'Objetos cercanos a la Tierra'),
          AvailabilityBand(
            key: const Key('neo-unavailable'),
            title: 'Acercamientos NEO no disponibles',
            message: state.neoError ?? 'JPL CAD no devolvió datos validados.',
            icon: Icons.scatter_plot_outlined,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SourceStrip(
          title: 'NEO · PRÓXIMOS 30 DÍAS · JPL CAD ${catalog.apiVersion}',
          freshness: state.neoFreshness,
        ),
        if (catalog.approaches.isEmpty)
          const AvailabilityBand(
            title: 'Sin resultados',
            message: 'La consulta válida no encontró acercamientos dentro de 0.05 au.',
            icon: Icons.check_circle_outline,
          )
        else
          ...catalog.approaches
              .take(10)
              .map(
                (item) => _NeoRow(
                  item: item,
                  onTap: () => context.push(
                    '/nasa/neo/${Uri.encodeComponent(item.designation)}',
                  ),
                ),
              ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Text(
            'Actualizado: ${_dateTimeUtc(catalog.fetchedAtUtc)}. Distancia nominal; el detalle conserva el intervalo 3σ. Fecha de acercamiento en escala TDB. Cercanía no implica visibilidad ni riesgo.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (state.neoError != null)
          _InlineWarning(message: 'NEO en caché: ${state.neoError}'),
      ],
    );
  }
}

class _ApodImage extends StatelessWidget {
  const _ApodImage({required this.entry, required this.height});

  final ApodEntry entry;
  final double height;

  @override
  Widget build(BuildContext context) {
    final url = entry.mediaUrl;
    if (url == null) return const SizedBox.shrink();
    final tokens = AstravelaTokens.of(context);
    final image = CachedNetworkImage(
      imageUrl: url.toString(),
      cacheKey: 'apod-${entry.stableId}',
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      memCacheWidth: 1400,
      placeholder: (context, _) => SizedBox(
        height: height,
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (context, _, _) => SizedBox(
        height: height,
        child: const AvailabilityBand(
          title: 'Imagen no disponible',
          message: 'Los metadatos permanecen disponibles.',
          icon: Icons.broken_image_outlined,
        ),
      ),
    );
    return Semantics(
      image: true,
      label: entry.altText ?? entry.title,
      child: tokens.redMode
          ? ClipRect(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(tokens.brass, BlendMode.color),
                child: image,
              ),
            )
          : image,
    );
  }
}

class _SourceStrip extends StatelessWidget {
  const _SourceStrip({required this.title, required this.freshness});

  final String title;
  final SpaceFreshness? freshness;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border.symmetric(horizontal: BorderSide(color: tokens.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.labelSmall),
          ),
          Text(
            _freshnessLabel(freshness),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: _freshnessColor(tokens, freshness)),
          ),
        ],
      ),
    );
  }
}

class _ArchiveRow extends StatelessWidget {
  const _ArchiveRow({required this.entry, required this.onTap});

  final ApodEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 64,
    title: Text(entry.title),
    subtitle: Text('${_date(entry.date)} · ${_mediaLabel(entry.mediaType)}'),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

class _NeoRow extends StatelessWidget {
  const _NeoRow({required this.item, required this.onTap});

  final NeoApproach item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('neo-${item.designation}'),
    minTileHeight: 76,
    title: Text(item.fullName ?? item.designation),
    subtitle: Text(
      '${item.closeApproachTdb} TDB · ${item.relativeVelocityKilometersPerSecond.toStringAsFixed(1)} km/s',
    ),
    trailing: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('${item.lunarDistances.toStringAsFixed(2)} LD'),
        const Text('nominal'),
      ],
    ),
    onTap: onTap,
  );
}

class _InlineWarning extends StatelessWidget {
  const _InlineWarning({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = AstravelaTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      color: tokens.bandA,
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: tokens.warn),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

String _freshnessLabel(SpaceFreshness? value) => switch (value) {
  SpaceFreshness.live => 'ACTUALIZADO',
  SpaceFreshness.cached => 'CACHÉ VIGENTE',
  SpaceFreshness.stale => 'CACHÉ ANTIGUA',
  null => 'SIN DATOS',
};

Color _freshnessColor(AstravelaTokens tokens, SpaceFreshness? value) =>
    switch (value) {
      SpaceFreshness.live => tokens.info,
      SpaceFreshness.cached => tokens.brass,
      SpaceFreshness.stale => tokens.warn,
      null => tokens.muted,
    };

String _mediaLabel(ApodMediaType type) => switch (type) {
  ApodMediaType.image => 'Imagen',
  ApodMediaType.video => 'Video',
  ApodMediaType.iframe => 'Contenido interactivo',
  ApodMediaType.other => 'Otro medio',
};

String _summary(String value) =>
    value.length <= 220 ? value : '${value.substring(0, 217)}…';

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
