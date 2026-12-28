import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_settings.dart';
import '../../../design_system/app_theme.dart';
import '../../location/domain/observer_location.dart';
import '../../orientation/application/orientation_controller.dart';
import '../../orientation/domain/orientation_models.dart';
import '../application/sky_map_controller.dart';
import '../domain/sky_projection.dart';

class SkyMapScreen extends ConsumerStatefulWidget {
  const SkyMapScreen({
    this.initialObjectId,
    this.initialUtc,
    this.initialObserver,
    super.key,
  });
  final String? initialObjectId;
  final DateTime? initialUtc;
  final ObserverLocation? initialObserver;
  @override
  ConsumerState<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends ConsumerState<SkyMapScreen>
    with WidgetsBindingObserver {
  static const _orientationOwner = 'sky-map';
  Offset? _lastFocal;
  double _lastScale = 1;
  bool _deepLinkApplied = false;
  bool _physicalTracking = false;
  late final OrientationController _orientationController;

  @override
  void initState() {
    super.initState();
    _orientationController = ref.read(orientationControllerProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _orientationController.stop(_orientationOwner);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final sky = ref.read(skyMapControllerProvider);
    if (_physicalTracking &&
        state == AppLifecycleState.resumed &&
        sky.location != null) {
      _orientationController.start(_orientationOwner, sky.location!);
    } else if (state != AppLifecycleState.resumed) {
      _orientationController.stop(_orientationOwner);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(skyMapControllerProvider);
    final controller = ref.read(skyMapControllerProvider.notifier);
    ref.listen(orientationControllerProvider, (previous, next) {
      final value = next.orientation;
      if (!_physicalTracking || value == null) return;
      if (value.quality == OrientationQuality.stale ||
          value.quality == OrientationQuality.unavailable) {
        return;
      }
      controller.orientCamera(
        value.azimuthDegrees,
        value.elevationDegrees,
        rollDegrees: value.rollDegrees,
      );
    });
    if (!_deepLinkApplied && state.status == SkyMapStatus.ready) {
      _deepLinkApplied = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (widget.initialObserver case final observer?) {
          await controller.setObserverLocation(observer);
        }
        if (widget.initialUtc != null) {
          await controller.setTime(widget.initialUtc!);
        }
        if (widget.initialObjectId != null) {
          controller.select(widget.initialObjectId);
        }
      });
    }
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: switch (state.status) {
          SkyMapStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          SkyMapStatus.noLocation => _MessageState(
            icon: Icons.location_off_outlined,
            title: 'Falta una localidad',
            message: state.message!,
            action: controller.load,
          ),
          SkyMapStatus.error => _MessageState(
            icon: Icons.error_outline,
            title: 'Planetario no disponible',
            message: state.message ?? 'Error desconocido',
            action: controller.load,
          ),
          SkyMapStatus.ready => _ready(state),
        },
      ),
    );
  }

  Widget _ready(SkyMapState state) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      final controller = ref.read(skyMapControllerProvider.notifier);
      final sensor = ref.watch(orientationControllerProvider);
      return Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: GestureDetector(
              key: const Key('sky-map-gesture-area'),
              behavior: HitTestBehavior.opaque,
              onScaleStart: (details) {
                if (_physicalTracking) _setPhysicalTracking(false, state);
                _lastFocal = details.localFocalPoint;
                _lastScale = 1;
              },
              onScaleUpdate: (details) {
                if (_lastFocal case final previous?) {
                  final delta = details.localFocalPoint - previous;
                  controller.pan(
                    -delta.dx / size.width * state.camera.fieldOfViewDegrees,
                    delta.dy / size.height * state.camera.fieldOfViewDegrees,
                  );
                }
                final relative = details.scale / _lastScale;
                if ((relative - 1).abs() > .002) controller.zoom(relative);
                _lastFocal = details.localFocalPoint;
                _lastScale = details.scale;
              },
              onTapUp: (details) =>
                  _selectNearest(details.localPosition, size, state),
              child: Semantics(
                label: 'Mapa celeste calculado. Hay una lista accesible de objetos.',
                image: true,
                child: CustomPaint(
                  painter: SkyMapPainter(
                    state: state,
                    redMode: ref.watch(appSettingsProvider).redMode,
                  ),
                ),
              ),
            ),
          ),
          Positioned(left: 0, right: 0, top: 0, child: _header(state)),
          if (_physicalTracking)
            Positioned(
              left: 12,
              right: 82,
              top: 78,
              child: _TrackingStatus(state: sensor),
            ),
          Positioned(
            right: 12,
            top: 78,
            child: Column(
              children: [
                _tool(Icons.layers_outlined, 'Capas', () => _layers(state)),
                _tool(Icons.schedule, 'Tiempo', () => _time(state)),
                if (widget.initialObserver == null)
                  _tool(
                    _physicalTracking ? Icons.sensors : Icons.sensors_off,
                    _physicalTracking
                        ? 'Desactivar orientación física'
                        : 'Orientar con el dispositivo',
                    () => _setPhysicalTracking(!_physicalTracking, state),
                  ),
                _tool(
                  Icons.center_focus_strong,
                  'Restablecer',
                  controller.resetCamera,
                ),
                _tool(
                  Icons.format_list_bulleted,
                  'Lista accesible',
                  () => _objectList(state),
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            bottom: state.selected == null ? 12 : 178,
            child: Wrap(
              spacing: 4,
              children: [
                for (final value in const [
                  ('N', 0.0),
                  ('E', 90.0),
                  ('S', 180.0),
                  ('O', 270.0),
                ])
                  ActionChip(
                    label: Text(value.$1),
                    onPressed: () => controller.orientTo(value.$2),
                  ),
              ],
            ),
          ),
          if (state.selected case final object?)
            Align(
              alignment: Alignment.bottomCenter,
              child: _ObjectPanel(object: object),
            ),
        ],
      );
    },
  );

  Widget _header(SkyMapState state) => Container(
    constraints: const BoxConstraints(minHeight: 78),
    padding: const EdgeInsets.fromLTRB(16, 8, 0, 8),
    decoration: BoxDecoration(
      color: AstravelaTokens.of(context).bandA,
      border: Border(
        bottom: BorderSide(color: AstravelaTokens.of(context).divider),
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.initialObserver == null
                    ? 'BÓVEDA CELESTE'
                    : 'BÓVEDA CELESTE · PLANIFICACIÓN VIRTUAL',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text(
                'AZ ${state.camera.azimuthDegrees.round().toString().padLeft(3, '0')}° · ALT ${state.camera.elevationDegrees.round()}° · FOV ${state.camera.fieldOfViewDegrees.round()}°',
                style: monoStyle(
                  context,
                  color: AstravelaTokens.of(context).brass,
                ),
              ),
              Text(
                '${state.atUtc.toIso8601String()} UTC',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        _HeaderControl(
          label: '−15°',
          tooltip: 'Girar quince grados al oeste',
          onPressed: () =>
              ref.read(skyMapControllerProvider.notifier).pan(-15, 0),
        ),
        _HeaderControl(
          label: 'S',
          tooltip: 'Centrar al sur',
          onPressed: () =>
              ref.read(skyMapControllerProvider.notifier).orientTo(180),
        ),
        _HeaderControl(
          label: '+15°',
          tooltip: 'Girar quince grados al este',
          onPressed: () =>
              ref.read(skyMapControllerProvider.notifier).pan(15, 0),
        ),
        IconButton(
          tooltip: 'Buscar objeto',
          onPressed: () => _search(state),
          icon: const Icon(Icons.search, size: 20),
        ),
      ],
    ),
  );

  Widget _tool(IconData icon, String tooltip, VoidCallback action) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Material(
      color: AstravelaTokens.of(context).bandA,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AstravelaTokens.of(context).divider),
      ),
      child: IconButton(tooltip: tooltip, onPressed: action, icon: Icon(icon)),
    ),
  );

  Future<void> _setPhysicalTracking(bool enabled, SkyMapState state) async {
    setState(() => _physicalTracking = enabled);
    final controller = _orientationController;
    if (enabled && state.location != null) {
      await controller.start(_orientationOwner, state.location!);
    } else {
      await controller.stop(_orientationOwner);
    }
  }

  void _selectNearest(Offset tap, Size size, SkyMapState state) {
    const projection = PerspectiveSkyProjection();
    SkyObjectSnapshot? nearest;
    var best = 30.0;
    for (final object in visibleSkyObjects(state)) {
      final p = projection.project(
        direction: SkyDirection(
          azimuthDegrees: object.azimuthDegrees,
          elevationDegrees: object.elevationDegrees,
        ),
        camera: state.camera,
        aspectRatio: size.width / size.height,
      );
      if (p == null) continue;
      final point = Offset(
        (p.xNormalized + 1) * size.width / 2,
        (p.yNormalized + 1) * size.height / 2,
      );
      final distance = (point - tap).distance;
      if (distance < best) {
        best = distance;
        nearest = object;
      }
    }
    if (nearest != null) {
      ref
          .read(skyMapControllerProvider.notifier)
          .select(nearest.id, center: false);
    }
  }

  Future<void> _search(SkyMapState state) async {
    final controller = ref.read(skyMapControllerProvider.notifier);
    final query = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final results = controller.search(query.text);
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .7,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  20 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Column(
                  children: [
                    TextField(
                      key: const Key('sky-search-field'),
                      controller: query,
                      autofocus: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        labelText: 'Planeta, estrella, constelación o HR',
                      ),
                      onChanged: (_) => update(() {}),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children:
                          [
                                ('Orión', 'HR 2061'),
                                ('Osa Mayor', 'HR 4301'),
                                ('Cruz del Sur', 'HR 4730'),
                              ]
                              .map(
                                (value) => ActionChip(
                                  label: Text(value.$1),
                                  onPressed: () {
                                    Navigator.pop(context);
                                    controller.select(value.$2);
                                  },
                                ),
                              )
                              .toList(),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) => _ObjectTile(
                          object: results[index],
                          onTap: () {
                            Navigator.pop(context);
                            controller.select(results[index].id);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    query.dispose();
  }

  Future<void> _layers(SkyMapState state) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => _LayersSheet(state: state),
  );

  Future<void> _time(SkyMapState state) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => _TimeSheet(state: state),
  );

  Future<void> _objectList(SkyMapState state) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ObjectList(state: state),
  );
}

Iterable<SkyObjectSnapshot> visibleSkyObjects(SkyMapState state) =>
    state.objects.where(
      (object) =>
          (state.layers.showBelowHorizon || object.isAboveHorizon) &&
          (object.visualMagnitude == null ||
              object.visualMagnitude! <= state.magnitudeLimit),
    );

class _HeaderControl extends StatelessWidget {
  const _HeaderControl({
    required this.label,
    required this.tooltip,
    required this.onPressed,
  });

  final String label;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onPressed,
      child: Container(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 52),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: AstravelaTokens.of(context).divider),
          ),
        ),
        child: Text(label, style: monoStyle(context, size: 12)),
      ),
    ),
  );
}

class _TrackingStatus extends StatelessWidget {
  const _TrackingStatus({required this.state});
  final OrientationState state;

  @override
  Widget build(BuildContext context) {
    final orientation = state.orientation;
    final text = state.loading
        ? 'Iniciando sensores…'
        : state.message ??
              (orientation == null
                  ? 'Sin orientación física · usa el modo manual'
                  : '${orientation.reference == OrientationNorthReference.trueNorth ? 'Norte verdadero' : 'Norte magnético'} · ${_quality(orientation.quality)}');
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .94),
          borderRadius: BorderRadius.zero,
          border: Border.all(color: AstroColors.warning),
        ),
        child: Text(text, style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }

  static String _quality(OrientationQuality quality) => switch (quality) {
    OrientationQuality.available => 'orientación disponible',
    OrientationQuality.limited => 'precisión limitada',
    OrientationQuality.magneticInterference => 'posible interferencia',
    OrientationQuality.noNorth => 'sin referencia norte',
    OrientationQuality.insufficientSensors => 'sensores insuficientes',
    OrientationQuality.stale => 'datos desactualizados',
    OrientationQuality.unavailable => 'no disponible',
  };
}

class SkyMapPainter extends CustomPainter {
  const SkyMapPainter({required this.state, required this.redMode});
  final SkyMapState state;
  final bool redMode;
  static const _projection = PerspectiveSkyProjection();
  static const _figures = <String, List<int>>{
    'Osa Mayor': [4301, 4295, 4554, 4660, 4905, 5054, 5191],
    'Orión': [2061, 1790, 1852, 1903, 1948, 2004, 1713],
    'Cruz del Sur': [4730, 4853, 4763, 4656, 4730],
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = redMode ? AstroColors.redSpace : AstroColors.space,
    );
    if (state.layers.horizontalGrid) _grid(canvas, size);
    if (state.layers.equatorialGrid) {
      for (final curve in state.equatorialGrid) {
        _curve(
          canvas,
          size,
          curve.points,
          (redMode ? AstroColors.redAccent : AstroColors.navigation).withValues(
            alpha: .28,
          ),
        );
      }
    }
    if (state.layers.ecliptic) {
      _curve(
        canvas,
        size,
        state.ecliptic,
        (redMode ? AstroColors.redAccent : AstroColors.solar).withValues(
          alpha: .7,
        ),
        width: 1.4,
      );
    }
    if (state.layers.constellationLines) _constellations(canvas, size);
    for (final object in visibleSkyObjects(state)) {
      final point = _point(object, size);
      if (point == null) continue;
      final selected = object.id == state.selectedId;
      final color = redMode
          ? AstroColors.redAccent
          : switch (object.kind) {
              SkyObjectKind.star => _starColor(object.star?.bvColorIndex),
              SkyObjectKind.sun => AstroColors.solar,
              SkyObjectKind.moon => AstroColors.celestial,
              SkyObjectKind.planet => AstroColors.navigation,
            };
      final radius = object.kind == SkyObjectKind.star
          ? (4.8 - (object.visualMagnitude ?? 4)).clamp(1.2, 6.2)
          : 5.5;
      if (selected) {
        canvas.drawCircle(
          point,
          radius + 7,
          Paint()..color = color.withValues(alpha: .25),
        );
      }
      canvas.drawCircle(point, radius, Paint()..color = color);
      if (selected ||
          object.kind != SkyObjectKind.star ||
          (object.visualMagnitude ?? 9) < 1) {
        _label(
          canvas,
          point + Offset(radius + 4, -radius),
          object.name,
          color,
          selected ? 13 : 10,
        );
      }
    }
    final center = size.center(Offset.zero);
    final cross = Paint()
      ..color = redMode ? AstroColors.redAccent : AstroColors.navigation;
    canvas.drawLine(
      center - const Offset(7, 0),
      center + const Offset(7, 0),
      cross,
    );
    canvas.drawLine(
      center - const Offset(0, 7),
      center + const Offset(0, 7),
      cross,
    );
    final zenith = _directionPoint(0, 90, size);
    if (zenith != null) {
      _label(canvas, zenith, 'ZÉNIT', AstroColors.favorable, 10);
    }
  }

  void _curve(
    Canvas canvas,
    Size size,
    List<SkyDirection> directions,
    Color color, {
    double width = .7,
  }) {
    final path = Path();
    Offset? previous;
    for (final direction in directions) {
      final point = _directionPoint(
        direction.azimuthDegrees,
        direction.elevationDegrees,
        size,
      );
      if (point == null ||
          (previous != null &&
              (point - previous).distance > size.longestSide * .35)) {
        previous = null;
        continue;
      }
      if (previous == null) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
      previous = point;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  void _grid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (redMode ? AstroColors.redAccent : AstroColors.technical)
          .withValues(alpha: .6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    for (final elevation in [-30.0, 0.0, 30.0, 60.0]) {
      final path = Path();
      var active = false;
      for (var az = 0.0; az <= 360; az += 2) {
        final point = _directionPoint(az, elevation, size);
        if (point == null) {
          active = false;
        } else if (!active) {
          path.moveTo(point.dx, point.dy);
          active = true;
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path, paint..strokeWidth = elevation == 0 ? 1.5 : .7);
    }
    for (final value in const [
      (0.0, 'N'),
      (90.0, 'E'),
      (180.0, 'S'),
      (270.0, 'O'),
    ]) {
      final point = _directionPoint(value.$1, 1, size);
      if (point != null) {
        _label(canvas, point, value.$2, AstroColors.favorable, 12);
      }
    }
  }

  void _constellations(Canvas canvas, Size size) {
    final byHr = {
      for (final value in state.objects)
        if (value.star != null) value.star!.hrNumber: value,
    };
    final paint = Paint()
      ..color = (redMode ? AstroColors.redAccent : AstroColors.deepSpace)
          .withValues(alpha: .65)
      ..strokeWidth = 1;
    for (final figure in _figures.entries) {
      Offset? anchor;
      for (var i = 0; i < figure.value.length - 1; i++) {
        final first = byHr[figure.value[i]];
        final second = byHr[figure.value[i + 1]];
        if (first == null || second == null) continue;
        final a = _point(first, size);
        final b = _point(second, size);
        if (a != null &&
            b != null &&
            (a - b).distance < size.longestSide * .45) {
          canvas.drawLine(a, b, paint);
          anchor ??= a;
        }
      }
      if (state.layers.constellationNames && anchor != null) {
        _label(
          canvas,
          anchor + const Offset(4, -15),
          '${figure.key} · figura Astravela',
          paint.color,
          9,
        );
      }
    }
  }

  Offset? _point(SkyObjectSnapshot object, Size size) =>
      _directionPoint(object.azimuthDegrees, object.elevationDegrees, size);

  Offset? _directionPoint(double az, double el, Size size) {
    final value = _projection.project(
      direction: SkyDirection(azimuthDegrees: az, elevationDegrees: el),
      camera: state.camera,
      aspectRatio: size.width / size.height,
    );
    return value == null
        ? null
        : Offset(
            (value.xNormalized + 1) * size.width / 2,
            (value.yNormalized + 1) * size.height / 2,
          );
  }

  Color _starColor(double? bv) {
    if (bv == null) return AstroColors.textPrimary;
    if (bv < 0) return const Color(0xFFBFD4FF);
    if (bv < .5) return AstroColors.textPrimary;
    if (bv < 1.2) return const Color(0xFFFFE3B0);
    return const Color(0xFFFFB080);
  }

  void _label(
    Canvas canvas,
    Offset point,
    String text,
    Color color,
    double fontSize,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 180);
    painter.paint(canvas, point);
  }

  @override
  bool shouldRepaint(covariant SkyMapPainter oldDelegate) =>
      oldDelegate.state != state || oldDelegate.redMode != redMode;
}

class _ObjectPanel extends ConsumerWidget {
  const _ObjectPanel({required this.object});
  final SkyObjectSnapshot object;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AstravelaTokens.of(context).bandA,
      border: Border(
        top: BorderSide(color: AstravelaTokens.of(context).divider),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'INSPECTOR DE OBJETO',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AstravelaTokens.of(context).brass),
              ),
              Text(
                object.name,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(object.id, style: Theme.of(context).textTheme.bodySmall),
              Text(
                '${object.kind.name} · ${object.isAboveHorizon ? 'sobre' : 'bajo'} el horizonte geométrico',
              ),
              Text(
                'Az ${object.azimuthDegrees.toStringAsFixed(1)}° · El ${object.elevationDegrees.toStringAsFixed(1)}°',
              ),
              Text(
                'AR ${object.rightAscensionDegrees.toStringAsFixed(3)}° · Dec ${object.declinationDegrees.toStringAsFixed(3)}°',
              ),
              Text(
                [
                  if (object.visualMagnitude != null)
                    'V ${object.visualMagnitude!.toStringAsFixed(2)} mag',
                  if (object.distanceLabel != null) object.distanceLabel!,
                ].join(' · '),
              ),
              if (object.kind == SkyObjectKind.sun)
                const Text(
                  'Representación cartográfica: nunca mires al Sol sin protección certificada.',
                  style: TextStyle(color: AstroColors.warning),
                ),
            ],
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Cerrar',
              onPressed: () =>
                  ref.read(skyMapControllerProvider.notifier).select(null),
              icon: const Icon(Icons.close),
            ),
            IconButton(
              tooltip: object.kind == SkyObjectKind.sun
                  ? 'Guía solar bloqueada'
                  : 'Localizar con brújula',
              onPressed: object.kind == SkyObjectKind.sun
                  ? null
                  : () {
                      final at = ref.read(skyMapControllerProvider).atUtc;
                      context.push(
                        Uri(
                          path: '/brujula',
                          queryParameters: {
                            'object': object.id,
                            'at': at.toIso8601String(),
                          },
                        ).toString(),
                      );
                    },
              icon: const Icon(Icons.explore_outlined),
            ),
          ],
        ),
      ],
    ),
  );
}

class _LayersSheet extends ConsumerWidget {
  const _LayersSheet({required this.state});
  final SkyMapState state;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(skyMapControllerProvider.notifier);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Capas astronómicas',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SwitchListTile(
            title: const Text('Horizonte y retícula horizontal'),
            value: state.layers.horizontalGrid,
            onChanged: (v) => controller.setLayers(
              state.layers.copyWith(horizontalGrid: v, horizon: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Figuras de constelaciones'),
            subtitle: const Text(
              'Trazos educativos propios; no son figuras oficiales IAU.',
            ),
            value: state.layers.constellationLines,
            onChanged: (v) => controller.setLayers(
              state.layers.copyWith(constellationLines: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Nombres de constelaciones'),
            value: state.layers.constellationNames,
            onChanged: (v) => controller.setLayers(
              state.layers.copyWith(constellationNames: v),
            ),
          ),
          SwitchListTile(
            title: const Text('Retícula ecuatorial'),
            value: state.layers.equatorialGrid,
            onChanged: (v) =>
                controller.setLayers(state.layers.copyWith(equatorialGrid: v)),
          ),
          SwitchListTile(
            title: const Text('Eclíptica media'),
            subtitle: const Text(
              'Oblicuidad media aproximada; no es una órbita.',
            ),
            value: state.layers.ecliptic,
            onChanged: (v) =>
                controller.setLayers(state.layers.copyWith(ecliptic: v)),
          ),
          SwitchListTile(
            title: const Text('Explorar bajo el horizonte'),
            subtitle: const Text('No incluye terreno, edificios ni relieve.'),
            value: state.layers.showBelowHorizon,
            onChanged: (v) => controller.setLayers(
              state.layers.copyWith(showBelowHorizon: v),
            ),
          ),
          ListTile(
            title: const Text('Magnitud visual límite'),
            subtitle: Slider(
              value: state.magnitudeLimit,
              min: -1.5,
              max: 4,
              divisions: 11,
              label: state.magnitudeLimit.toStringAsFixed(1),
              onChanged: controller.setMagnitudeLimit,
            ),
          ),
          const ListTile(
            enabled: false,
            title: Text('Límites oficiales IAU'),
            subtitle: Text(
              'Pendientes de importar y validar sin simplificación.',
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeSheet extends ConsumerWidget {
  const _TimeSheet({required this.state});
  final SkyMapState state;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(skyMapControllerProvider.notifier);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tiempo de simulación',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              '${state.atUtc.toIso8601String()} UTC\nZona local: ${state.location!.ianaTimeZone}',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => controller.step(const Duration(hours: -1)),
                  child: const Text('−1 h'),
                ),
                FilledButton.icon(
                  onPressed: controller.togglePlayback,
                  icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
                  label: Text(state.isPlaying ? 'Pausar' : 'Reproducir'),
                ),
                OutlinedButton(
                  onPressed: () => controller.step(const Duration(hours: 1)),
                  child: const Text('+1 h'),
                ),
                OutlinedButton(
                  onPressed: controller.now,
                  child: const Text('Ahora'),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Fecha'),
                  onPressed: () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: state.atUtc,
                      firstDate: DateTime.utc(1900),
                      lastDate: DateTime.utc(2100, 12, 31),
                    );
                    if (selected != null) {
                      await controller.setTime(
                        DateTime.utc(
                          selected.year,
                          selected.month,
                          selected.day,
                          state.atUtc.hour,
                          state.atUtc.minute,
                        ),
                      );
                    }
                  },
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.access_time),
                  label: const Text('Hora UTC'),
                  onPressed: () async {
                    final selected = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(state.atUtc),
                    );
                    if (selected != null) {
                      await controller.setTime(
                        DateTime.utc(
                          state.atUtc.year,
                          state.atUtc.month,
                          state.atUtc.day,
                          selected.hour,
                          selected.minute,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1 min/s')),
                ButtonSegment(value: 10, label: Text('10 min/s')),
                ButtonSegment(value: 60, label: Text('1 h/s')),
              ],
              selected: {state.playbackMinutesPerSecond},
              onSelectionChanged: (value) =>
                  controller.setPlaybackSpeed(value.first),
            ),
            const SizedBox(height: 8),
            const Text('Rango estelar validado: 1900–2100. El motor usa UTC.'),
          ],
        ),
      ),
    );
  }
}

class _ObjectList extends ConsumerWidget {
  const _ObjectList({required this.state});
  final SkyMapState state;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final values = visibleSkyObjects(state).toList()
      ..sort((a, b) => b.elevationDegrees.compareTo(a.elevationDegrees));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Lista accesible de objetos',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: values.length,
                itemBuilder: (context, index) => _ObjectTile(
                  object: values[index],
                  onTap: () {
                    Navigator.pop(context);
                    ref
                        .read(skyMapControllerProvider.notifier)
                        .select(values[index].id);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ObjectTile extends StatelessWidget {
  const _ObjectTile({required this.object, required this.onTap});
  final SkyObjectSnapshot object;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(object.name),
    subtitle: Text(
      '${object.id} · az ${object.azimuthDegrees.toStringAsFixed(1)}° · el ${object.elevationDegrees.toStringAsFixed(1)}°${object.visualMagnitude == null ? '' : ' · V ${object.visualMagnitude!.toStringAsFixed(2)}'}',
    ),
    onTap: onTap,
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
          Icon(icon, size: 56),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: action, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}
