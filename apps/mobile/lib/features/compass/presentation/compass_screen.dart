import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/app_theme.dart';
import '../../orientation/application/orientation_controller.dart';
import '../../orientation/domain/orientation_models.dart';
import '../../sky_map/application/sky_map_controller.dart';
import '../domain/target_guidance.dart';

class CompassScreen extends ConsumerStatefulWidget {
  const CompassScreen({this.initialObjectId, this.initialUtc, super.key});

  final String? initialObjectId;
  final DateTime? initialUtc;

  @override
  ConsumerState<CompassScreen> createState() => _CompassScreenState();
}

class _CompassScreenState extends ConsumerState<CompassScreen>
    with WidgetsBindingObserver {
  static const _owner = 'compass';
  bool _initialized = false;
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
    _orientationController.stop(_owner);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final sky = ref.read(skyMapControllerProvider);
    if (state == AppLifecycleState.resumed && sky.location != null) {
      _orientationController.start(_owner, sky.location!);
    } else if (state != AppLifecycleState.resumed) {
      _orientationController.stop(_owner);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sky = ref.watch(skyMapControllerProvider);
    final sensor = ref.watch(orientationControllerProvider);
    if (!_initialized && sky.status == SkyMapStatus.ready) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final controller = ref.read(skyMapControllerProvider.notifier);
        if (widget.initialUtc != null) {
          await controller.setTime(widget.initialUtc!);
        }
        if (widget.initialObjectId != null) {
          controller.select(widget.initialObjectId);
        }
        if (mounted && sky.location != null) {
          await _orientationController.start(_owner, sky.location!);
        }
      });
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Brújula celeste')),
      body: SafeArea(child: _body(sky, sensor)),
    );
  }

  Widget _body(SkyMapState sky, OrientationState sensor) {
    if (sky.status == SkyMapStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (sky.location == null) {
      return const _CompassMessage(
        icon: Icons.location_off_outlined,
        title: 'Falta una localidad',
        message: 'Selecciona una localidad manual o automática desde Inicio.',
      );
    }
    final orientation = sensor.orientation;
    final target = sky.selected;
    final sun = sky.objects
        .where((value) => value.kind == SkyObjectKind.sun)
        .firstOrNull;
    TargetGuidance? guidance;
    if (orientation != null && target != null) {
      final sunDistance = sun == null
          ? 180.0
          : OrientationMath.angularSeparation(
              azimuthA: target.azimuthDegrees,
              elevationA: target.elevationDegrees,
              azimuthB: sun.azimuthDegrees,
              elevationB: sun.elevationDegrees,
            );
      guidance = const TargetGuidanceCalculator().calculate(
        orientation: orientation,
        targetAzimuthDegrees: target.azimuthDegrees,
        targetElevationDegrees: target.elevationDegrees,
        targetIsSun: target.kind == SkyObjectKind.sun,
        separationFromSunDegrees: sunDistance,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          sky.location!.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1,
          child: Semantics(
            label: orientation == null
                ? 'Brújula sin lectura'
                : 'Brújula, rumbo verdadero ${orientation.azimuthDegrees.round()} grados',
            image: true,
            child: CustomPaint(
              painter: _CompassPainter(
                orientation: orientation,
                targetAzimuth: guidance?.status == GuidanceStatus.solarBlocked
                    ? null
                    : target?.azimuthDegrees,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (sensor.loading)
          const Center(child: CircularProgressIndicator())
        else if (orientation == null)
          _CompassMessage(
            icon: Icons.sensors_off_outlined,
            title: 'Orientación no disponible',
            message: sensor.message ?? 'El emulador o dispositivo no entregó un vector de rotación absoluto.',
          )
        else ...[
          Text(
            '${orientation.azimuthDegrees.toStringAsFixed(1)}° · ${_cardinal(orientation.azimuthDegrees)}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(
            'Elevación ${orientation.elevationDegrees.toStringAsFixed(1)}° · ${orientation.reference == OrientationNorthReference.trueNorth ? 'norte verdadero' : 'norte magnético'}',
            textAlign: TextAlign.center,
          ),
          Text(
            _qualityLabel(orientation.quality),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: orientation.quality == OrientationQuality.available
                  ? AstroColors.favorable
                  : AstroColors.warning,
            ),
          ),
        ],
        const Divider(height: 32),
        Row(
          children: [
            Expanded(
              child: Text(
                target == null ? 'Sin objetivo' : 'Objetivo: ${target.name}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _chooseTarget(sky),
              icon: const Icon(Icons.search),
              label: const Text('Elegir'),
            ),
          ],
        ),
        if (target != null)
          Text(
            'Az ${target.azimuthDegrees.toStringAsFixed(1)}° · El ${target.elevationDegrees.toStringAsFixed(1)}° · ${sky.atUtc.toIso8601String().substring(0, 16)} UTC',
          ),
        if (guidance != null) ...[
          const SizedBox(height: 12),
          _GuidanceCard(guidance: guidance),
        ],
        const SizedBox(height: 20),
        const Text(
          'Sostén la pantalla hacia ti y apunta la cámara trasera al cielo. Es una ayuda educativa: la calibración magnética, fundas metálicas y el entorno pueden degradarla.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Future<void> _chooseTarget(SkyMapState state) async {
    final candidates = state.objects
        .where((value) => value.isAboveHorizon)
        .take(80)
        .toList(growable: false);
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .7,
          child: ListView.builder(
            itemCount: candidates.length,
            itemBuilder: (context, index) {
              final object = candidates[index];
              return ListTile(
                title: Text(object.name),
                subtitle: Text(
                  '${object.kind.name} · Az ${object.azimuthDegrees.toStringAsFixed(0)}° · El ${object.elevationDegrees.toStringAsFixed(0)}°',
                ),
                onTap: () => Navigator.pop(context, object.id),
              );
            },
          ),
        ),
      ),
    );
    if (selected != null) {
      ref
          .read(skyMapControllerProvider.notifier)
          .select(selected, center: false);
    }
  }

  static String _cardinal(double degrees) {
    const values = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    return values[((degrees + 22.5) ~/ 45) % 8];
  }

  static String _qualityLabel(OrientationQuality quality) => switch (quality) {
    OrientationQuality.available => 'Lectura disponible',
    OrientationQuality.limited => 'Precisión del sensor limitada',
    OrientationQuality.magneticInterference =>
      'Posible interferencia magnética: calibra y aléjate de metal',
    OrientationQuality.stale => 'Lectura desactualizada',
    OrientationQuality.noNorth => 'Norte no disponible',
    OrientationQuality.insufficientSensors => 'Sensores insuficientes',
    OrientationQuality.unavailable => 'Orientación no disponible',
  };
}

class _GuidanceCard extends StatelessWidget {
  const _GuidanceCard({required this.guidance});
  final TargetGuidance guidance;

  @override
  Widget build(BuildContext context) {
    final (icon, text, warning) = switch (guidance.status) {
      GuidanceStatus.solarBlocked => (
        Icons.wb_sunny_outlined,
        'Guía bloqueada por seguridad solar. Nunca apuntes los ojos ni óptica sin filtro certificado hacia el Sol o su cercanía.',
        true,
      ),
      GuidanceStatus.belowHorizon => (
        Icons.horizontal_rule,
        'El objetivo está bajo el horizonte geométrico.',
        false,
      ),
      GuidanceStatus.nearZenith => (
        Icons.vertical_align_top,
        'Cerca del cenit: mueve el dispositivo hacia el marcador; izquierda/derecha no es estable.',
        false,
      ),
      GuidanceStatus.aligned => (
        Icons.check_circle_outline,
        'Alineación aproximada (${guidance.angularSeparationDegrees.toStringAsFixed(1)}°).',
        false,
      ),
      GuidanceStatus.active => (
        guidance.azimuthDeltaDegrees < 0 ? Icons.turn_left : Icons.turn_right,
        '${guidance.azimuthDeltaDegrees.abs().toStringAsFixed(0)}° ${guidance.azimuthDeltaDegrees < 0 ? 'a la izquierda' : 'a la derecha'} · ${guidance.elevationDeltaDegrees.abs().toStringAsFixed(0)}° ${guidance.elevationDeltaDegrees < 0 ? 'abajo' : 'arriba'}',
        false,
      ),
    };
    return Card(
      color: warning ? AstroColors.warning.withValues(alpha: .12) : null,
      child: ListTile(leading: Icon(icon), title: Text(text)),
    );
  }
}

class _CompassMessage extends StatelessWidget {
  const _CompassMessage({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 40),
        Text(title),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter({
    required this.orientation,
    required this.targetAzimuth,
  });
  final PhysicalOrientation? orientation;
  final double? targetAzimuth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) * .43;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AstroColors.technical;
    canvas.drawCircle(center, radius, ring);
    final heading = orientation?.azimuthDegrees ?? 0;
    for (var degrees = 0; degrees < 360; degrees += 15) {
      final angle = (degrees - heading - 90) * math.pi / 180;
      final outer = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final inner =
          center +
          Offset(math.cos(angle), math.sin(angle)) *
              (radius - (degrees % 45 == 0 ? 18 : 9));
      canvas.drawLine(inner, outer, ring);
    }
    _label(canvas, center + Offset(0, -radius + 28), 'N', AstroColors.warning);
    if (targetAzimuth != null && orientation != null) {
      final angle = (targetAzimuth! - heading - 90) * math.pi / 180;
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius * .7);
      canvas.drawCircle(point, 9, Paint()..color = AstroColors.favorable);
    }
    final needle = Path()
      ..moveTo(center.dx, center.dy - radius * .52)
      ..lineTo(center.dx - 8, center.dy + 12)
      ..lineTo(center.dx + 8, center.dy + 12)
      ..close();
    canvas.drawPath(needle, Paint()..color = AstroColors.warning);
  }

  void _label(Canvas canvas, Offset center, String text, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) =>
      oldDelegate.orientation != orientation ||
      oldDelegate.targetAzimuth != targetAzimuth;
}
