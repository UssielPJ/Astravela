import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_settings.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil y observación')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _DemoNotice(),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  key: const Key('red-mode-toggle'),
                  secondary: const Icon(Icons.visibility_outlined),
                  title: const Text('Modo rojo'),
                  subtitle: const Text(
                    'Reduce luz azul y brillo para preservar adaptación nocturna.',
                  ),
                  value: settings.redMode,
                  onChanged: controller.setRedMode,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  key: const Key('reduce-motion-toggle'),
                  secondary: const Icon(Icons.motion_photos_off_outlined),
                  title: const Text('Movimiento reducido'),
                  subtitle: const Text(
                    'Mantiene la información y detiene ambientación continua.',
                  ),
                  value: settings.reduceMotion,
                  onChanged: controller.setReduceMotion,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.location_on_outlined),
              title: Text('Localidad manual'),
              subtitle: Text(
                'No se solicita GPS. La localidad elegida y sus coordenadas se guardan solo en este dispositivo.',
              ),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.cloud_off_outlined),
              title: Text('Modo local sin cuenta'),
              subtitle: Text(
                'No usa cuenta ni Firebase. Solo una búsqueda o actualización explícita contacta Open-Meteo.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: .35),
      ),
    ),
    child: const Row(
      children: [
        Icon(Icons.science_outlined),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            'Astravela es un nombre e identificador provisionales. Pronóstico, cálculos, catálogo y datos DEMO se identifican por separado.',
          ),
        ),
      ],
    ),
  );
}
