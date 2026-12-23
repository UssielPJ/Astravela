import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../home/application/home_controller.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({required this.eventId, super.key});
  final String eventId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Detalle del fenómeno')),
    body: FutureBuilder(
      future: ref.read(observatoryRepositoryProvider).findEvent(eventId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final event = snapshot.data;
        if (event == null) {
          return const Center(child: Text('Evento no disponible'));
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Chip(label: Text('DATOS DE DEMOSTRACIÓN')),
            const SizedBox(height: 16),
            Text(
              event.category,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              event.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(event.summary),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DESDE TU UBICACIÓN DEMO',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      icon: Icons.schedule,
                      label: 'Ventana',
                      value: event.bestWindowLabel,
                    ),
                    _DetailRow(
                      icon: Icons.visibility_outlined,
                      label: 'Evaluación',
                      value: event.visibilityLabel,
                    ),
                    const _DetailRow(
                      icon: Icons.help_outline,
                      label: 'Azimut / elevación',
                      value: 'No disponible · motor pendiente',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.source_outlined),
                title: Text(event.provenance.sourceName),
                subtitle: Text(
                  'Tipo: ${event.provenance.kind.name} · método ${event.provenance.methodVersion}',
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => context.push('/brujula'),
              icon: const Icon(Icons.explore_outlined),
              label: const Text('Abrir brújula preliminar'),
            ),
          ],
        );
      },
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(value),
            ],
          ),
        ),
      ],
    ),
  );
}
