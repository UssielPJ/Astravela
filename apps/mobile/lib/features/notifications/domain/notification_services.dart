import 'package:timezone/timezone.dart' as tz;

import '../../events/domain/astronomical_event.dart';
import 'notification_models.dart';

abstract interface class Clock {
  DateTime nowUtc();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

class PendingPlatformNotification {
  const PendingPlatformNotification(this.platformId, this.payload);

  final int platformId;
  final String? payload;
}

abstract interface class LocalNotificationProvider {
  Future<void> initialize();
  Future<NotificationPermissionStatus> permissionStatus();
  Future<NotificationPermissionStatus> requestPermission();
  Future<void> schedule(
    NotificationRecord record,
    AlertPreferences preferences,
  );
  Future<void> cancel(int platformId);
  Future<List<PendingPlatformNotification>> pending();
  Future<void> showTest(
    NotificationRecord record,
    AlertPreferences preferences,
  );
}

abstract interface class RemoteNotificationProvider {
  bool get isConfigured;
  Future<bool> registerVoluntarily();
  Future<void> revoke();
}

class DisabledRemoteNotificationProvider implements RemoteNotificationProvider {
  const DisabledRemoteNotificationProvider();

  @override
  bool get isConfigured => false;

  @override
  Future<bool> registerVoluntarily() async => false;

  @override
  Future<void> revoke() async {}
}

class NotificationRuleEngine {
  const NotificationRuleEngine();

  static const allowedAdvances = <int>[1440, 720, 180, 60, 30, 15];
  static const supportedCategories = <NotificationCategory>{
    NotificationCategory.lunarPhases,
    NotificationCategory.seasons,
  };

  NotificationRecord? reminderFor({
    required AstronomicalEvent event,
    required int advanceMinutes,
    required DateTime nowUtc,
    required String presentationTimeZone,
    required AlertPreferences preferences,
    ObservationContext? observationContext,
  }) {
    if (!allowedAdvances.contains(advanceMinutes)) return null;
    if (event.temporalPrecision != EventTemporalPrecision.minute &&
        event.temporalPrecision != EventTemporalPrecision.hour) {
      return null;
    }
    if (event.status == AstronomicalEventStatus.cancelled || event.isDemo) {
      return null;
    }
    final category = categoryFor(event.type);
    if (category == null || !supportedCategories.contains(category)) {
      return null;
    }
    var scheduled = event.maximumUtc.toUtc().subtract(
      Duration(minutes: advanceMinutes),
    );
    scheduled = applyQuietHours(
      scheduled,
      event.maximumUtc.toUtc(),
      presentationTimeZone,
      preferences.quietHours,
    );
    if (!scheduled.isAfter(nowUtc.toUtc())) return null;
    final revision =
        '${event.catalogVersion}:${event.sourceUpdatedAt.toUtc().millisecondsSinceEpoch}';
    final stable =
        'notification-v1|${event.id}|$revision|$advanceMinutes|$presentationTimeZone';
    final id = 'local:${_stableHash(stable).toRadixString(16)}';
    return NotificationRecord(
      id: id,
      platformId: _stableHash(id) & 0x7fffffff,
      eventId: event.id,
      category: category,
      title: event.title,
      body: 'Recordatorio astronómico · $advanceMinutes min antes',
      createdAtUtc: nowUtc.toUtc(),
      scheduledAtUtc: scheduled,
      expiresAtUtc: event.maximumUtc.toUtc().add(const Duration(hours: 24)),
      presentationTimeZone: presentationTimeZone,
      observationContext: observationContext,
      priority: preferences.priority,
      advanceMinutes: advanceMinutes,
      source: NotificationSource.personalReminder,
      sourceRevision: revision,
      scheduleStatus: NotificationScheduleStatus.draft,
      readStatus: NotificationReadStatus.unread,
      origin: NotificationOrigin.local,
      deepLink: NotificationDeepLink.event(event.id),
    );
  }

  NotificationRecord testNotification(DateTime nowUtc) {
    const stable = 'notification-v1|system-test';
    return NotificationRecord(
      id: 'test:${_stableHash(stable).toRadixString(16)}',
      platformId: _stableHash(stable) & 0x7fffffff,
      eventId: null,
      category: NotificationCategory.systemTest,
      title: 'Prueba de Astravela',
      body: 'Notificación local de prueba. No corresponde a un fenómeno real.',
      createdAtUtc: nowUtc.toUtc(),
      scheduledAtUtc: nowUtc.toUtc(),
      expiresAtUtc: nowUtc.toUtc().add(const Duration(hours: 1)),
      presentationTimeZone: 'Etc/UTC',
      priority: NotificationPriority.normal,
      advanceMinutes: 0,
      source: NotificationSource.test,
      sourceRevision: 'test-v1',
      scheduleStatus: NotificationScheduleStatus.scheduled,
      readStatus: NotificationReadStatus.unread,
      origin: NotificationOrigin.local,
      deepLink: NotificationDeepLink.center,
      observedAtUtc: nowUtc.toUtc(),
    );
  }

  static NotificationCategory? categoryFor(
    AstronomicalEventType type,
  ) => switch (type) {
    AstronomicalEventType.lunarPhase => NotificationCategory.lunarPhases,
    AstronomicalEventType.season => NotificationCategory.seasons,
    AstronomicalEventType.meteorShower => NotificationCategory.meteorShowers,
    AstronomicalEventType.eclipse => NotificationCategory.eclipses,
    AstronomicalEventType.conjunction ||
    AstronomicalEventType.angularApproach => NotificationCategory.conjunctions,
    AstronomicalEventType.planetaryOpportunity => NotificationCategory.planets,
    AstronomicalEventType.smallBodyApproach => NotificationCategory.asteroids,
    AstronomicalEventType.satellitePass => NotificationCategory.satellites,
    AstronomicalEventType.solarActivity => NotificationCategory.solarActivity,
  };

  static DateTime applyQuietHours(
    DateTime scheduledUtc,
    DateTime eventUtc,
    String ianaTimeZone,
    QuietHours quiet,
  ) {
    if (!quiet.enabled) return scheduledUtc.toUtc();
    final location = tz.getLocation(ianaTimeZone);
    final local = tz.TZDateTime.from(scheduledUtc.toUtc(), location);
    final minute = local.hour * 60 + local.minute;
    final crossesMidnight = quiet.startMinuteOfDay >= quiet.endMinuteOfDay;
    final inside = crossesMidnight
        ? minute >= quiet.startMinuteOfDay || minute < quiet.endMinuteOfDay
        : minute >= quiet.startMinuteOfDay && minute < quiet.endMinuteOfDay;
    if (!inside) return scheduledUtc.toUtc();
    var endDay = tz.TZDateTime(location, local.year, local.month, local.day);
    if (crossesMidnight && minute >= quiet.startMinuteOfDay) {
      endDay = endDay.add(const Duration(days: 1));
    }
    final adjusted = tz.TZDateTime(
      location,
      endDay.year,
      endDay.month,
      endDay.day,
      quiet.endMinuteOfDay ~/ 60,
      quiet.endMinuteOfDay % 60,
    ).toUtc();
    return adjusted.isBefore(eventUtc.toUtc())
        ? adjusted
        : scheduledUtc.toUtc();
  }

  static int _stableHash(String value) {
    var hash = 0x811c9dc5;
    for (final byte in value.codeUnits) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash;
  }
}
