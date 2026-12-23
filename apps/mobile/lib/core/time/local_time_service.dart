import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

class LocalTimeService {
  LocalTimeService() {
    ensureInitialized();
  }

  static bool _initialized = false;

  static void ensureInitialized() {
    if (_initialized) return;
    timezone_data.initializeTimeZones();
    _initialized = true;
  }

  timezone.TZDateTime atLocation(DateTime instant, String ianaTimeZone) {
    final location = timezone.getLocation(ianaTimeZone);
    return timezone.TZDateTime.from(instant.toUtc(), location);
  }

  String formatDateTime(DateTime instant, String ianaTimeZone) {
    final local = atLocation(instant, ianaTimeZone);
    const weekdays = <String>[
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];
    const months = <String>[
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute · ${weekdays[local.weekday - 1]} '
        '${local.day} de ${months[local.month - 1]}';
  }

  String formatHour(DateTime instant, String ianaTimeZone) {
    final local = atLocation(instant, ianaTimeZone);
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
