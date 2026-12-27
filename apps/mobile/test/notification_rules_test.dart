import 'package:astravela/core/domain/data_provenance.dart';
import 'package:astravela/core/time/local_time_service.dart';
import 'package:astravela/features/events/domain/astronomical_event.dart';
import 'package:astravela/features/notifications/domain/notification_models.dart';
import 'package:astravela/features/notifications/domain/notification_services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(LocalTimeService.ensureInitialized);

  const engine = NotificationRuleEngine();
  final now = DateTime.utc(2027, 1, 1, 0);

  test('stable reminder identifiers survive repeated generation', () {
    final first = engine.reminderFor(
      event: eventAt(DateTime.utc(2027, 2, 1, 12)),
      advanceMinutes: 60,
      nowUtc: now,
      presentationTimeZone: 'America/Mexico_City',
      preferences: const AlertPreferences(),
    );
    final second = engine.reminderFor(
      event: eventAt(DateTime.utc(2027, 2, 1, 12)),
      advanceMinutes: 60,
      nowUtc: now.add(const Duration(days: 1)),
      presentationTimeZone: 'America/Mexico_City',
      preferences: const AlertPreferences(),
    );
    expect(first?.id, second?.id);
    expect(first?.platformId, second?.platformId);
  });

  test(
    'advance selection changes deterministic identifier and UTC schedule',
    () {
      final event = eventAt(DateTime.utc(2027, 2, 1, 12));
      final hour = engine.reminderFor(
        event: event,
        advanceMinutes: 60,
        nowUtc: now,
        presentationTimeZone: 'Etc/UTC',
        preferences: const AlertPreferences(),
      )!;
      final day = engine.reminderFor(
        event: event,
        advanceMinutes: 1440,
        nowUtc: now,
        presentationTimeZone: 'Etc/UTC',
        preferences: const AlertPreferences(),
      )!;
      expect(hour.id, isNot(day.id));
      expect(hour.scheduledAtUtc, DateTime.utc(2027, 2, 1, 11));
      expect(day.scheduledAtUtc, DateTime.utc(2027, 1, 31, 12));
    },
  );

  test('quiet hours move a reminder to local end when still before event', () {
    final adjusted = NotificationRuleEngine.applyQuietHours(
      DateTime.utc(2027, 1, 15, 5), // 23:00 previous day in Mexico City.
      DateTime.utc(2027, 1, 15, 18),
      'America/Mexico_City',
      const QuietHours(enabled: true),
    );
    expect(adjusted, DateTime.utc(2027, 1, 15, 13)); // 07:00 local.
  });

  test('quiet hours do not move a reminder beyond the event', () {
    final original = DateTime.utc(2027, 1, 15, 5);
    final adjusted = NotificationRuleEngine.applyQuietHours(
      original,
      DateTime.utc(2027, 1, 15, 6),
      'America/Mexico_City',
      const QuietHours(enabled: true),
    );
    expect(adjusted, original);
  });

  test('approximate interval events and unsupported meteors are rejected', () {
    expect(
      engine.reminderFor(
        event: eventAt(
          DateTime.utc(2027, 2, 1),
          type: AstronomicalEventType.meteorShower,
          precision: EventTemporalPrecision.interval,
        ),
        advanceMinutes: 60,
        nowUtc: now,
        presentationTimeZone: 'Etc/UTC',
        preferences: const AlertPreferences(),
      ),
      isNull,
    );
  });

  test('expired advances and unsupported values are rejected', () {
    final event = eventAt(now.add(const Duration(minutes: 30)));
    expect(
      engine.reminderFor(
        event: event,
        advanceMinutes: 60,
        nowUtc: now,
        presentationTimeZone: 'Etc/UTC',
        preferences: const AlertPreferences(),
      ),
      isNull,
    );
    expect(
      engine.reminderFor(
        event: eventAt(now.add(const Duration(days: 2))),
        advanceMinutes: 7,
        nowUtc: now,
        presentationTimeZone: 'Etc/UTC',
        preferences: const AlertPreferences(),
      ),
      isNull,
    );
  });

  test('deep links reject external schemes and arbitrary paths', () {
    expect(NotificationDeepLink.parse('https://evil.example/a'), isNull);
    expect(NotificationDeepLink.parse('/admin/delete'), isNull);
    expect(NotificationDeepLink.parse('/evento/known-id'), isNotNull);
    expect(NotificationDeepLink.parse('/pronostico'), isNotNull);
  });

  test('remote payload rejects expired, oversized and external content', () {
    final valid = <String, Object?>{
      'messageId': 'm-1',
      'title': 'Fase lunar',
      'body': 'Información validada',
      'createdAtUtc': now.toIso8601String(),
      'expiresAtUtc': now.add(const Duration(hours: 1)).toIso8601String(),
      'category': NotificationCategory.lunarPhases.name,
      'deepLink': '/eventos',
    };
    expect(RemoteNotificationPayload.parse(valid, now), isNotNull);
    expect(
      RemoteNotificationPayload.parse({
        ...valid,
        'expiresAtUtc': now
            .subtract(const Duration(seconds: 1))
            .toIso8601String(),
      }, now),
      isNull,
    );
    expect(
      RemoteNotificationPayload.parse({
        ...valid,
        'deepLink': 'https://evil.test',
      }, now),
      isNull,
    );
    expect(
      RemoteNotificationPayload.parse({
        ...valid,
        'title': List.filled(121, 'x').join(),
      }, now),
      isNull,
    );
  });

  test('notification JSON round trip preserves origin and read state', () {
    final record = engine
        .testNotification(now)
        .copyWith(readStatus: NotificationReadStatus.read);
    final restored = NotificationRecord.fromJson(record.toJson());
    expect(restored.id, record.id);
    expect(restored.origin, NotificationOrigin.local);
    expect(restored.readStatus, NotificationReadStatus.read);
    expect(restored.observedAtUtc, now);
  });
}

AstronomicalEvent eventAt(
  DateTime at, {
  AstronomicalEventType type = AstronomicalEventType.lunarPhase,
  EventTemporalPrecision precision = EventTemporalPrecision.minute,
}) => AstronomicalEvent(
  id: 'event:${type.name}:${at.toIso8601String()}',
  type: type,
  subtype: 'fixture',
  title: 'Evento validado',
  description: 'Fixture',
  celestialBodies: const ['Moon'],
  maximumUtc: at,
  presentationTimeZone: 'Etc/UTC',
  temporalPrecision: precision,
  geographicScope: EventGeographicScope.global,
  localVisibility: EventLocalVisibility.global,
  importance: EventImportance.notable,
  status: AstronomicalEventStatus.scheduled,
  provenance: DataProvenance(
    sourceName: 'Fixture',
    sourceUrl: Uri.parse('https://example.test'),
    retrievedAt: DateTime.utc(2026),
    kind: DataKind.calculated,
    quality: DataQuality.verified,
    methodVersion: 'fixture-v1',
  ),
  sourceUpdatedAt: DateTime.utc(2026),
  validUntil: DateTime.utc(2028),
  catalogVersion: 'fixture-v1',
  uncertainty: EventUncertainty.low,
);
