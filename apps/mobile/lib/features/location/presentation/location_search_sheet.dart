import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as timezone;

import '../../../core/time/local_time_service.dart';
import '../../home/application/home_controller.dart';
import '../domain/automatic_location.dart';
import '../domain/observer_location.dart';

class LocationSearchSheet extends ConsumerStatefulWidget {
  const LocationSearchSheet({super.key});

  @override
  ConsumerState<LocationSearchSheet> createState() =>
      _LocationSearchSheetState();
}

class _LocationSearchSheetState extends ConsumerState<LocationSearchSheet> {
  final _queryController = TextEditingController();
  List<ObserverLocation> _results = const [];
  bool _loading = false;
  bool _selecting = false;
  bool _locating = false;
  AutomaticLocationStatus? _automaticStatus;
  String? _message;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    final query = _queryController.text.trim();
    if (query.length < 2) {
      setState(() => _message = 'Escribe al menos dos caracteres.');
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final results = await ref
          .read(homeControllerProvider.notifier)
          .searchLocations(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _message = results.isEmpty ? 'No encontramos localidades.' : null;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _message = 'No fue posible buscar: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _select(ObserverLocation location) async {
    setState(() => _selecting = true);
    try {
      await ref.read(homeControllerProvider.notifier).selectLocation(location);
      if (mounted) Navigator.of(context).pop();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _selecting = false;
        _message = 'No fue posible guardar la localidad: $error';
      });
    }
  }

  Future<void> _useDeviceLocation() async {
    setState(() {
      _locating = true;
      _message = 'Solicitando una lectura solo para esta acción…';
      _automaticStatus = null;
    });
    final result = await ref.read(automaticLocationSourceProvider).acquire();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _automaticStatus = result.status;
      _message = result.message;
    });
    final fix = result.fix;
    if (!result.isSuccess || fix == null) return;
    final previous = await ref
        .read(locationRepositoryProvider)
        .currentLocation();
    if (!mounted) return;
    final zone = await _confirmTimeZone(previous?.ianaTimeZone ?? 'UTC', fix);
    if (!mounted || zone == null) return;
    final precision = switch (fix.precision) {
      LocationPrecision.approximate => 'aproximada',
      LocationPrecision.precise => 'precisa',
      LocationPrecision.unknown => 'sin precisión declarada',
    };
    await _select(
      ObserverLocation(
        id: 'device-${fix.timestampUtc.millisecondsSinceEpoch}',
        label: 'Ubicación del dispositivo ($precision)',
        latitudeDegrees: fix.latitudeDegrees,
        longitudeDegrees: fix.longitudeDegrees,
        elevationMeters: fix.elevationMeters,
        accuracyMeters: fix.horizontalAccuracyMeters,
        ianaTimeZone: zone,
      ),
    );
  }

  Future<String?> _confirmTimeZone(
    String initial,
    AutomaticLocationFix fix,
  ) async {
    LocalTimeService.ensureInitialized();
    final controller = TextEditingController(text: initial);
    String? error;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Confirma la zona horaria'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'El GPS no entrega una zona IANA. Confirma la zona física; no usamos automáticamente la del teléfono.',
              ),
              const SizedBox(height: 8),
              Text(
                'Lectura de hace ${fix.ageAt(DateTime.now()).inSeconds.abs()} s'
                '${fix.horizontalAccuracyMeters == null ? '' : ' · precisión horizontal ±${fix.horizontalAccuracyMeters!.round()} m'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('automatic-timezone'),
                controller: controller,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: 'Zona IANA',
                  hintText: 'America/Monterrey',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final candidate = controller.text.trim();
                try {
                  timezone.getLocation(candidate);
                  Navigator.pop(context, candidate);
                } on timezone.LocationNotFoundException {
                  update(() => error = 'Usa un identificador IANA válido.');
                }
              },
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    return value;
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Cambiar localidad',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Cerrar',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Text('La localidad se guarda solo en este dispositivo.'),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              key: const Key('use-device-location'),
              onPressed: _locating || _selecting ? null : _useDeviceLocation,
              icon: _locating
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: const Text('Usar mi ubicación'),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Solo al tocar el botón se solicita ubicación de primer plano. Puedes conceder aproximada o precisa; nunca se usa en segundo plano.',
            style: TextStyle(fontSize: 12),
          ),
          if (_automaticStatus == AutomaticLocationStatus.serviceDisabled)
            TextButton(
              onPressed: () => ref
                  .read(automaticLocationSourceProvider)
                  .openLocationSettings(),
              child: const Text('Abrir ajustes de ubicación'),
            ),
          if (_automaticStatus ==
              AutomaticLocationStatus.permissionDeniedForever)
            TextButton(
              onPressed: () =>
                  ref.read(automaticLocationSourceProvider).openAppSettings(),
              child: const Text('Abrir permisos de la app'),
            ),
          const Divider(height: 24),
          const Text('O busca manualmente, sin permiso GPS:'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('location-query'),
                  controller: _queryController,
                  enabled: !_selecting,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: const InputDecoration(
                    labelText: 'Ciudad o localidad',
                    hintText: 'Ej. Montemorelos, Nuevo León',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('location-search'),
                tooltip: 'Buscar localidad',
                onPressed: _loading || _selecting ? null : _search,
                icon: _loading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.arrow_forward),
              ),
            ],
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(_message!, key: const Key('location-message')),
          ],
          if (_results.isNotEmpty) ...[
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _results.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final location = _results[index];
                  return ListTile(
                    enabled: !_selecting,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(location.label),
                    subtitle: Text(
                      '${location.ianaTimeZone}'
                      '${location.elevationMeters == null ? '' : ' · ${location.elevationMeters!.round()} m'}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _select(location),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 8),
          const Text(
            'Geocodificación: Open-Meteo / GeoNames',
            style: TextStyle(fontSize: 11),
          ),
        ],
      ),
    ),
  );
}
