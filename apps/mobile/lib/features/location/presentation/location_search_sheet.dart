import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/application/home_controller.dart';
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
          const Text(
            'Búsqueda manual · sin permiso GPS. Se guarda solo en este dispositivo.',
          ),
          const SizedBox(height: 16),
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
