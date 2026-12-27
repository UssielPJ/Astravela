import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/local_time_service.dart';
import '../application/notification_controller.dart';
import '../domain/notification_models.dart';
import '../domain/notification_services.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  var _section = 0;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Centro de alertas')),
      body: switch (state.status) {
        NotificationCenterStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        NotificationCenterStatus.error => _Message(
          icon: Icons.error_outline,
          text: state.message ?? 'No fue posible cargar las alertas.',
          action: () =>
              ref.read(notificationControllerProvider.notifier).load(),
        ),
        NotificationCenterStatus.ready => RefreshIndicator(
          onRefresh: () =>
              ref.read(notificationControllerProvider.notifier).load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              _PermissionCard(state: state),
              if (state.message != null) ...[
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(state.message!),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Pendientes')),
                  ButtonSegment(value: 1, label: Text('Historial')),
                  ButtonSegment(value: 2, label: Text('Preferencias')),
                ],
                selected: {_section},
                onSelectionChanged: (value) =>
                    setState(() => _section = value.first),
              ),
              const SizedBox(height: 16),
              if (_section == 0) _ScheduledSection(state: state),
              if (_section == 1) _HistorySection(state: state),
              if (_section == 2) _PreferencesSection(state: state),
              const SizedBox(height: 16),
              _UpcomingEventsCard(),
            ],
          ),
        ),
      },
    );
  }
}

class _PermissionCard extends ConsumerWidget {
  const _PermissionCard({required this.state});
  final NotificationCenterState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                state.permission == NotificationPermissionStatus.granted
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Android: ${_permissionLabel(state.permission)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Las alertas locales funcionan sin cuenta, Internet ni Firebase. El permiso sólo se solicita tras una acción explícita.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (state.permission != NotificationPermissionStatus.granted)
                OutlinedButton(
                  onPressed: () => ref
                      .read(notificationControllerProvider.notifier)
                      .requestPermission(),
                  child: const Text('Autorizar notificaciones'),
                ),
              OutlinedButton.icon(
                onPressed: () async {
                  final shown = await ref
                      .read(notificationControllerProvider.notifier)
                      .showTest();
                  if (!shown && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Android no permitió mostrar la prueba.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.science_outlined),
                label: const Text('Enviar prueba local'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ScheduledSection extends ConsumerWidget {
  const _ScheduledSection({required this.state});
  final NotificationCenterState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = state.pending;
    if (records.isEmpty) {
      return const _Empty(
        icon: Icons.notifications_none,
        title: 'No hay recordatorios pendientes',
        body: 'Abre un evento validado y usa «Crear recordatorio».',
      );
    }
    return Column(
      children: records
          .map(
            (record) => _NotificationTile(
              record: record,
              trailing: IconButton(
                tooltip: 'Cancelar recordatorio',
                onPressed: () => ref
                    .read(notificationControllerProvider.notifier)
                    .cancel(record.id),
                icon: const Icon(Icons.cancel_outlined),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _HistorySection extends ConsumerWidget {
  const _HistorySection({required this.state});
  final NotificationCenterState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = state.records
        .where(
          (record) =>
              record.source == NotificationSource.test ||
              record.scheduleStatus == NotificationScheduleStatus.expired ||
              record.scheduleStatus == NotificationScheduleStatus.cancelled,
        )
        .toList();
    if (records.isEmpty) {
      return const _Empty(
        icon: Icons.history,
        title: 'Sin historial local',
        body: 'Astravela no afirma entregas que Android no haya confirmado.',
      );
    }
    return Column(
      children: records
          .map(
            (record) => _NotificationTile(
              record: record,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  final controller = ref.read(
                    notificationControllerProvider.notifier,
                  );
                  value == 'read'
                      ? controller.markRead(record.id)
                      : controller.deleteHistory(record.id);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'read',
                    child: Text('Marcar como leída'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Eliminar historial'),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _PreferencesSection extends ConsumerWidget {
  const _PreferencesSection({required this.state});
  final NotificationCenterState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notificationControllerProvider.notifier);
    final preferences = state.preferences;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Categorías', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final category in NotificationCategory.values.where(
          (value) => value != NotificationCategory.systemTest,
        ))
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: preferences.enabledCategories.contains(category),
            onChanged:
                NotificationRuleEngine.supportedCategories.contains(category)
                ? (enabled) {
                    final categories = {...preferences.enabledCategories};
                    enabled
                        ? categories.add(category)
                        : categories.remove(category);
                    controller.updatePreferences(
                      preferences.copyWith(enabledCategories: categories),
                    );
                  }
                : null,
            title: Text(_categoryLabel(category)),
            subtitle: Text(
              NotificationRuleEngine.supportedCategories.contains(category)
                  ? 'Disponible con eventos calculados y validados.'
                  : 'No disponible todavía; no genera alertas DEMO.',
            ),
          ),
        const Divider(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: preferences.quietHours.enabled,
          onChanged: (enabled) => controller.updatePreferences(
            preferences.copyWith(
              quietHours: QuietHours(
                enabled: enabled,
                startMinuteOfDay: preferences.quietHours.startMinuteOfDay,
                endMinuteOfDay: preferences.quietHours.endMinuteOfDay,
              ),
            ),
          ),
          title: const Text('Horario silencioso · 22:00–07:00'),
          subtitle: const Text(
            'Usa la zona IANA guardada en cada recordatorio. Se ajusta sólo si aún queda antes del evento.',
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: preferences.sound,
          onChanged: (value) =>
              controller.updatePreferences(preferences.copyWith(sound: value)),
          title: const Text('Sonido'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: preferences.vibration,
          onChanged: (value) => controller.updatePreferences(
            preferences.copyWith(vibration: value),
          ),
          title: const Text('Vibración'),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: const Text('Alertas remotas · desactivadas'),
            subtitle: Text(
              state.remoteConfigured
                  ? 'Firebase está configurado, pero el registro sigue siendo voluntario.'
                  : 'No existe configuración Firebase autorizada. Los adaptadores y validación están preparados; no se registra este dispositivo.',
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.record, required this.trailing});
  final NotificationRecord record;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(
        record.readStatus == NotificationReadStatus.unread
            ? Icons.notifications_active_outlined
            : Icons.notifications_outlined,
      ),
      title: Text(record.title),
      subtitle: Text(
        '${LocalTimeService().formatDateTime(record.scheduledAtUtc, record.presentationTimeZone)} · ${record.presentationTimeZone}\n${_originLabel(record.origin)} · ${_scheduleStatusLabel(record.scheduleStatus)}',
      ),
      isThreeLine: true,
      trailing: trailing,
      onTap: () {
        final link = NotificationDeepLink.parse(record.deepLink.value);
        if (link != null) context.push(link.value);
      },
    ),
  );
}

String _originLabel(NotificationOrigin origin) => switch (origin) {
  NotificationOrigin.local => 'Local',
  NotificationOrigin.remote => 'Remota',
  NotificationOrigin.simulated => 'Prueba',
};

String _scheduleStatusLabel(NotificationScheduleStatus status) =>
    switch (status) {
      NotificationScheduleStatus.draft => 'Pendiente de permiso',
      NotificationScheduleStatus.scheduled => 'Programada',
      NotificationScheduleStatus.cancelled => 'Cancelada',
      NotificationScheduleStatus.expired => 'Vencida',
      NotificationScheduleStatus.failed => 'No programada',
    };

class _UpcomingEventsCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: ListTile(
      leading: const Icon(Icons.event_available_outlined),
      title: const Text('Eventos próximos'),
      subtitle: const Text(
        'Consulta el calendario y crea recordatorios sólo en eventos con instante validado.',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/eventos'),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 40),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(body, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    required this.action,
  });
  final IconData icon;
  final String text;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: action, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}

String _permissionLabel(NotificationPermissionStatus status) =>
    switch (status) {
      NotificationPermissionStatus.pending => 'permiso pendiente',
      NotificationPermissionStatus.granted => 'permitidas',
      NotificationPermissionStatus.denied => 'permiso denegado',
      NotificationPermissionStatus.disabledBySystem =>
        'desactivadas en el sistema',
      NotificationPermissionStatus.unavailable => 'estado no disponible',
    };

String _categoryLabel(NotificationCategory category) => switch (category) {
  NotificationCategory.meteorShowers => 'Lluvias de meteoros',
  NotificationCategory.eclipses => 'Eclipses',
  NotificationCategory.conjunctions => 'Conjunciones',
  NotificationCategory.lunarPhases => 'Fases lunares',
  NotificationCategory.planets => 'Planetas',
  NotificationCategory.comets => 'Cometas',
  NotificationCategory.asteroids => 'Asteroides',
  NotificationCategory.satellites => 'Satélites',
  NotificationCategory.iss => 'ISS',
  NotificationCategory.auroras => 'Auroras',
  NotificationCategory.solarActivity => 'Actividad solar',
  NotificationCategory.favorableConditions => 'Condiciones favorables',
  NotificationCategory.seasons => 'Estaciones astronómicas',
  NotificationCategory.systemTest => 'Prueba del sistema',
};
