import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/features/notifications/application/notification_coordinator.dart';
import 'package:astravela/features/notifications/data/notification_store.dart';
import 'package:astravela/features/notifications/domain/notification_models.dart';
import 'package:astravela/features/notifications/domain/notification_services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2027, 1, 1);

  test(
    'reconcile schedules once and deduplicates platform pending IDs',
    () async {
      final platform = FakeLocalProvider();
      final store = NotificationStore(MemoryKeyValueStore());
      final coordinator = NotificationCoordinator(
        store,
        platform,
        FixedClock(now),
      );
      final record = fixtureRecord(now.add(const Duration(days: 2)));
      final first = await coordinator.reconcile(
        [record, record],
        const AlertPreferences(),
        NotificationPermissionStatus.granted,
      );
      expect(platform.scheduled, [record.platformId]);
      expect(first.records, hasLength(1));
      await coordinator.reconcile(
        first.records,
        const AlertPreferences(),
        NotificationPermissionStatus.granted,
      );
      expect(platform.scheduled, [record.platformId]);
    },
  );

  test('denied permission keeps a draft and does not schedule', () async {
    final platform = FakeLocalProvider();
    final coordinator = NotificationCoordinator(
      NotificationStore(MemoryKeyValueStore()),
      platform,
      FixedClock(now),
    );
    final result = await coordinator.reconcile(
      [fixtureRecord(now.add(const Duration(days: 2)))],
      const AlertPreferences(),
      NotificationPermissionStatus.denied,
    );
    expect(platform.scheduled, isEmpty);
    expect(
      result.records.single.scheduleStatus,
      NotificationScheduleStatus.draft,
    );
  });

  test('expired reminders are not delivered late', () async {
    final platform = FakeLocalProvider();
    final record = fixtureRecord(
      now.subtract(const Duration(days: 2)),
      expires: now.subtract(const Duration(seconds: 1)),
    );
    platform.pendingValues.add(
      PendingPlatformNotification(record.platformId, null),
    );
    final result =
        await NotificationCoordinator(
          NotificationStore(MemoryKeyValueStore()),
          platform,
          FixedClock(now),
        ).reconcile(
          [record],
          const AlertPreferences(),
          NotificationPermissionStatus.granted,
        );
    expect(
      result.records.single.scheduleStatus,
      NotificationScheduleStatus.expired,
    );
    expect(platform.cancelled, [record.platformId]);
    expect(platform.scheduled, isEmpty);
  });

  test(
    'cancelled and disabled-category reminders leave platform pending',
    () async {
      final platform = FakeLocalProvider();
      final cancelled = fixtureRecord(now.add(const Duration(days: 2)))
          .copyWith(scheduleStatus: NotificationScheduleStatus.cancelled);
      final disabled = fixtureRecord(
        now.add(const Duration(days: 3)),
        id: 'disabled',
        platformId: 778,
      );
      platform.pendingValues.addAll([
        PendingPlatformNotification(cancelled.platformId, null),
        PendingPlatformNotification(disabled.platformId, null),
      ]);
      final result =
          await NotificationCoordinator(
            NotificationStore(MemoryKeyValueStore()),
            platform,
            FixedClock(now),
          ).reconcile(
            [cancelled, disabled],
            const AlertPreferences(enabledCategories: {}),
            NotificationPermissionStatus.granted,
          );
      expect(
        platform.cancelled,
        containsAll([cancelled.platformId, disabled.platformId]),
      );
      expect(
        result.records.last.scheduleStatus,
        NotificationScheduleStatus.draft,
      );
    },
  );

  test('daily frequency and rolling horizon bound pending work', () async {
    final platform = FakeLocalProvider();
    final records = [
      fixtureRecord(now.add(const Duration(hours: 10)), id: 'a', platformId: 1),
      fixtureRecord(now.add(const Duration(hours: 11)), id: 'b', platformId: 2),
      fixtureRecord(now.add(const Duration(days: 181)), id: 'c', platformId: 3),
    ];
    final result =
        await NotificationCoordinator(
          NotificationStore(MemoryKeyValueStore()),
          platform,
          FixedClock(now),
        ).reconcile(
          records,
          const AlertPreferences(maxPerDay: 1),
          NotificationPermissionStatus.granted,
        );
    expect(platform.scheduled, [1]);
    expect(result.scheduledCount, 1);
  });

  test('store persists preferences and records offline', () async {
    final store = NotificationStore(MemoryKeyValueStore());
    final record = fixtureRecord(now.add(const Duration(days: 1)));
    const preferences = AlertPreferences(
      defaultAdvanceMinutes: 30,
      quietHours: QuietHours(enabled: true),
      sound: false,
      remoteEnabled: false,
    );
    await store.saveRecords([record]);
    await store.savePreferences(preferences);
    await store.markPermissionRequested();
    expect((await store.loadRecords()).single.id, record.id);
    expect((await store.loadPreferences()).defaultAdvanceMinutes, 30);
    expect((await store.loadPreferences()).quietHours.enabled, isTrue);
    expect(await store.permissionWasRequested(), isTrue);
  });
}

class FixedClock implements Clock {
  const FixedClock(this.value);
  final DateTime value;
  @override
  DateTime nowUtc() => value;
}

class FakeLocalProvider implements LocalNotificationProvider {
  final scheduled = <int>[];
  final cancelled = <int>[];
  final pendingValues = <PendingPlatformNotification>[];

  @override
  Future<void> initialize() async {}
  @override
  Future<NotificationPermissionStatus> permissionStatus() async =>
      NotificationPermissionStatus.granted;
  @override
  Future<NotificationPermissionStatus> requestPermission() async =>
      NotificationPermissionStatus.granted;
  @override
  Future<void> schedule(
    NotificationRecord record,
    AlertPreferences preferences,
  ) async {
    scheduled.add(record.platformId);
    if (!pendingValues.any((value) => value.platformId == record.platformId)) {
      pendingValues.add(
        PendingPlatformNotification(record.platformId, record.deepLink.value),
      );
    }
  }

  @override
  Future<void> cancel(int platformId) async {
    cancelled.add(platformId);
    pendingValues.removeWhere((value) => value.platformId == platformId);
  }

  @override
  Future<List<PendingPlatformNotification>> pending() async => [
    ...pendingValues,
  ];
  @override
  Future<void> showTest(
    NotificationRecord record,
    AlertPreferences preferences,
  ) async {}
}

NotificationRecord fixtureRecord(
  DateTime scheduled, {
  DateTime? expires,
  String id = 'record',
  int platformId = 77,
}) => NotificationRecord(
  id: id,
  platformId: platformId,
  eventId: 'event',
  category: NotificationCategory.lunarPhases,
  title: 'Evento',
  body: 'Recordatorio',
  createdAtUtc: DateTime.utc(2026),
  scheduledAtUtc: scheduled,
  expiresAtUtc: expires ?? scheduled.add(const Duration(days: 1)),
  presentationTimeZone: 'Etc/UTC',
  priority: NotificationPriority.normal,
  advanceMinutes: 60,
  source: NotificationSource.personalReminder,
  sourceRevision: 'v1',
  scheduleStatus: NotificationScheduleStatus.draft,
  readStatus: NotificationReadStatus.unread,
  origin: NotificationOrigin.local,
  deepLink: NotificationDeepLink.event('event'),
);
