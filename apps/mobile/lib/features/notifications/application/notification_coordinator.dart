import '../data/notification_store.dart';
import '../domain/notification_models.dart';
import '../domain/notification_services.dart';

class ReconciliationResult {
  const ReconciliationResult(this.records, this.scheduledCount);
  final List<NotificationRecord> records;
  final int scheduledCount;
}

class NotificationCoordinator {
  NotificationCoordinator(this._store, this._localProvider, this._clock);

  static const schedulingHorizon = Duration(days: 180);
  static const maxPending = 64;

  final NotificationStore _store;
  final LocalNotificationProvider _localProvider;
  final Clock _clock;

  Future<ReconciliationResult> reconcile(
    List<NotificationRecord> input,
    AlertPreferences preferences,
    NotificationPermissionStatus permission,
  ) async {
    final now = _clock.nowUtc();
    final horizon = now.add(schedulingHorizon);
    final platformPending = await _localProvider.pending();
    final pendingIds = platformPending.map((value) => value.platformId).toSet();
    final records = <NotificationRecord>[];
    var scheduledCount = 0;
    var dailyCounts = <String, int>{};
    final seenRecordIds = <String>{};
    final sorted = [...input]
      ..sort((a, b) => a.scheduledAtUtc.compareTo(b.scheduledAtUtc));
    for (final record in sorted) {
      if (!seenRecordIds.add(record.id)) continue;
      if (record.scheduleStatus == NotificationScheduleStatus.cancelled) {
        if (pendingIds.contains(record.platformId)) {
          await _localProvider.cancel(record.platformId);
        }
        records.add(record);
        continue;
      }
      if (!record.expiresAtUtc.isAfter(now)) {
        if (pendingIds.contains(record.platformId)) {
          await _localProvider.cancel(record.platformId);
        }
        records.add(
          record.copyWith(scheduleStatus: NotificationScheduleStatus.expired),
        );
        continue;
      }
      if (!record.scheduledAtUtc.isAfter(now) ||
          record.scheduledAtUtc.isAfter(horizon)) {
        records.add(record);
        continue;
      }
      final day = record.scheduledAtUtc.toIso8601String().substring(0, 10);
      final count = dailyCounts[day] ?? 0;
      final categoryEnabled = preferences.enabledCategories.contains(
        record.category,
      );
      final canSchedule =
          permission == NotificationPermissionStatus.granted &&
          categoryEnabled &&
          scheduledCount < maxPending &&
          count < preferences.maxPerDay;
      if (canSchedule && !pendingIds.contains(record.platformId)) {
        await _localProvider.schedule(record, preferences);
        pendingIds.add(record.platformId);
      }
      if (canSchedule) {
        scheduledCount++;
        dailyCounts[day] = count + 1;
        records.add(
          record.copyWith(scheduleStatus: NotificationScheduleStatus.scheduled),
        );
      } else {
        if (pendingIds.contains(record.platformId)) {
          await _localProvider.cancel(record.platformId);
        }
        records.add(
          record.copyWith(scheduleStatus: NotificationScheduleStatus.draft),
        );
      }
    }
    await _store.saveRecords(records);
    return ReconciliationResult(List.unmodifiable(records), scheduledCount);
  }
}
