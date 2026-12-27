import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/local_time_service.dart';
import '../../events/domain/astronomical_event.dart';
import '../../home/application/home_controller.dart';
import '../application/notification_controller.dart';
import '../domain/notification_services.dart';

Future<void> showReminderSheet(
  BuildContext context,
  WidgetRef ref,
  AstronomicalEvent event,
) async {
  final category = NotificationRuleEngine.categoryFor(event.type);
  final supported =
      category != null &&
      NotificationRuleEngine.supportedCategories.contains(category) &&
      !event.isDemo &&
      (event.temporalPrecision == EventTemporalPrecision.minute ||
          event.temporalPrecision == EventTemporalPrecision.hour) &&
      event.maximumUtc.isAfter(DateTime.now().toUtc());
  if (!supported) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Este evento no tiene un instante validado compatible con recordatorios.',
        ),
      ),
    );
    return;
  }
  final location = await ref.read(locationRepositoryProvider).currentLocation();
  if (!context.mounted) return;
  final existing = ref
      .read(notificationControllerProvider)
      .records
      .where(
        (record) =>
            record.eventId == event.id &&
            record.scheduleStatus.name != 'cancelled',
      )
      .map((record) => record.advanceMinutes)
      .toSet();
  final selected = existing.isEmpty ? <int>{60} : {...existing};
  final zone = location?.ianaTimeZone ?? event.presentationTimeZone;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setModalState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  existing.isEmpty
                      ? 'Crear recordatorio'
                      : 'Modificar recordatorio',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(event.title),
                Text(
                  'Instante del evento: ${LocalTimeService().formatDateTime(event.maximumUtc, zone)} · $zone',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                for (final minutes in NotificationRuleEngine.allowedAdvances)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: selected.contains(minutes),
                    title: Text(_advanceLabel(minutes)),
                    subtitle: Text(
                      LocalTimeService().formatDateTime(
                        event.maximumUtc.subtract(Duration(minutes: minutes)),
                        zone,
                      ),
                    ),
                    onChanged: (value) => setModalState(() {
                      value == true
                          ? selected.add(minutes)
                          : selected.remove(minutes);
                    }),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Android puede retrasar alarmas inexactas por batería, reposo o ajustes del fabricante.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: selected.isEmpty
                        ? null
                        : () async {
                            final count = await ref
                                .read(notificationControllerProvider.notifier)
                                .createReminders(event, selected, location);
                            if (!sheetContext.mounted) return;
                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  count == 0
                                      ? 'No se creó un recordatorio válido.'
                                      : '$count recordatorio(s) guardado(s).',
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Guardar recordatorios'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String _advanceLabel(int minutes) {
  if (minutes == 1440) return '24 horas antes';
  if (minutes == 720) return '12 horas antes';
  if (minutes == 60) return '1 hora antes';
  if (minutes >= 60) return '${minutes ~/ 60} horas antes';
  return '$minutes minutos antes';
}
