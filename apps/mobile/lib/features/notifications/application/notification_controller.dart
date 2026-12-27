import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/local_time_service.dart';
import '../../events/domain/astronomical_event.dart';
import '../../home/application/home_controller.dart';
import '../../location/domain/observer_location.dart';
import '../data/firebase_remote_notification_provider.dart';
import '../data/flutter_local_notification_provider.dart';
import '../data/notification_store.dart';
import '../domain/notification_models.dart';
import '../domain/notification_services.dart';
import 'notification_coordinator.dart';

enum NotificationCenterStatus { loading, ready, error }

class NotificationCenterState {
  const NotificationCenterState({
    required this.status,
    this.records = const [],
    this.preferences = const AlertPreferences(),
    this.permission = NotificationPermissionStatus.pending,
    this.remoteConfigured = false,
    this.message,
  });

  final NotificationCenterStatus status;
  final List<NotificationRecord> records;
  final AlertPreferences preferences;
  final NotificationPermissionStatus permission;
  final bool remoteConfigured;
  final String? message;

  int get unreadCount => records
      .where(
        (record) =>
            record.readStatus == NotificationReadStatus.unread &&
            record.scheduleStatus != NotificationScheduleStatus.cancelled,
      )
      .length;

  List<NotificationRecord> get pending => records
      .where(
        (record) =>
            record.source != NotificationSource.test &&
            (record.scheduleStatus == NotificationScheduleStatus.scheduled ||
                record.scheduleStatus == NotificationScheduleStatus.draft),
      )
      .toList(growable: false);
}

final notificationClockProvider = Provider<Clock>((ref) => const SystemClock());

final localNotificationProvider = Provider<LocalNotificationProvider>(
  (ref) => FlutterLocalNotificationProvider(),
);

final remoteNotificationProvider = Provider<RemoteNotificationProvider>(
  (ref) => const FirebaseRemoteNotificationProvider(),
);

final notificationStoreProvider = Provider<NotificationStore>(
  (ref) => NotificationStore(ref.watch(keyValueStoreProvider)),
);

final notificationRuleEngineProvider = Provider<NotificationRuleEngine>(
  (ref) => const NotificationRuleEngine(),
);

final notificationControllerProvider =
    NotifierProvider<NotificationController, NotificationCenterState>(
      NotificationController.new,
    );

class NotificationController extends Notifier<NotificationCenterState> {
  @override
  NotificationCenterState build() {
    Future<void>.microtask(load);
    return const NotificationCenterState(
      status: NotificationCenterStatus.loading,
    );
  }

  Future<void> load() async {
    try {
      LocalTimeService.ensureInitialized();
      final store = ref.read(notificationStoreProvider);
      final provider = ref.read(localNotificationProvider);
      await provider.initialize();
      final requested = await store.permissionWasRequested();
      var permission = await provider.permissionStatus();
      if (!requested &&
          permission != NotificationPermissionStatus.granted &&
          permission != NotificationPermissionStatus.unavailable) {
        permission = NotificationPermissionStatus.pending;
      }
      final preferences = await store.loadPreferences();
      final records = await store.loadRecords();
      final result = await _coordinator.reconcile(
        records,
        preferences,
        permission,
      );
      state = NotificationCenterState(
        status: NotificationCenterStatus.ready,
        records: result.records,
        preferences: preferences,
        permission: permission,
        remoteConfigured: ref.read(remoteNotificationProvider).isConfigured,
      );
    } on Object catch (error) {
      state = NotificationCenterState(
        status: NotificationCenterStatus.error,
        message: 'No fue posible cargar las alertas: $error',
      );
    }
  }

  NotificationCoordinator get _coordinator => NotificationCoordinator(
    ref.read(notificationStoreProvider),
    ref.read(localNotificationProvider),
    ref.read(notificationClockProvider),
  );

  Future<NotificationPermissionStatus> requestPermission() async {
    final store = ref.read(notificationStoreProvider);
    await store.markPermissionRequested();
    final result = await ref
        .read(localNotificationProvider)
        .requestPermission();
    state = NotificationCenterState(
      status: NotificationCenterStatus.ready,
      records: state.records,
      preferences: state.preferences,
      permission: result,
      remoteConfigured: state.remoteConfigured,
    );
    return result;
  }

  Future<int> createReminders(
    AstronomicalEvent event,
    Iterable<int> advances,
    ObserverLocation? location,
  ) async {
    var permission = state.permission;
    if (permission != NotificationPermissionStatus.granted) {
      permission = await requestPermission();
    }
    final now = ref.read(notificationClockProvider).nowUtc();
    final timeZone = location?.ianaTimeZone ?? event.presentationTimeZone;
    final observation = location == null
        ? null
        : ObservationContext(
            locationId: location.id,
            locationLabel: location.label,
            ianaTimeZone: location.ianaTimeZone,
          );
    final additions = advances
        .map(
          (advance) => ref
              .read(notificationRuleEngineProvider)
              .reminderFor(
                event: event,
                advanceMinutes: advance,
                nowUtc: now,
                presentationTimeZone: timeZone,
                preferences: state.preferences,
                observationContext: observation,
              ),
        )
        .whereType<NotificationRecord>()
        .toList(growable: false);
    final desiredIds = additions.map((record) => record.id).toSet();
    final byId = <String, NotificationRecord>{};
    for (final record in state.records) {
      if (record.eventId == event.id && !desiredIds.contains(record.id)) {
        byId[record.id] = record.copyWith(
          scheduleStatus: NotificationScheduleStatus.cancelled,
        );
      } else if (!desiredIds.contains(record.id)) {
        byId[record.id] = record;
      }
    }
    for (final record in additions) {
      byId[record.id] = record;
    }
    final result = await _coordinator.reconcile(
      byId.values.toList(),
      state.preferences,
      permission,
    );
    state = NotificationCenterState(
      status: NotificationCenterStatus.ready,
      records: result.records,
      preferences: state.preferences,
      permission: permission,
      remoteConfigured: state.remoteConfigured,
      message: permission == NotificationPermissionStatus.granted
          ? 'Recordatorio actualizado.'
          : 'Recordatorio guardado, pero Android no permite mostrarlo.',
    );
    return additions.length;
  }

  Future<void> cancel(String id) async {
    final records = state.records.map((record) {
      if (record.id != id) return record;
      return record.copyWith(
        scheduleStatus: NotificationScheduleStatus.cancelled,
      );
    }).toList();
    final result = await _coordinator.reconcile(
      records,
      state.preferences,
      state.permission,
    );
    _replace(records: result.records, message: 'Recordatorio cancelado.');
  }

  Future<void> markRead(String id) async {
    final records = state.records.map((record) {
      return record.id == id
          ? record.copyWith(readStatus: NotificationReadStatus.read)
          : record;
    }).toList();
    await ref.read(notificationStoreProvider).saveRecords(records);
    _replace(records: records);
  }

  Future<void> deleteHistory(String id) async {
    final target = state.records.where((record) => record.id == id).firstOrNull;
    if (target?.scheduleStatus == NotificationScheduleStatus.scheduled) return;
    final records = state.records.where((record) => record.id != id).toList();
    await ref.read(notificationStoreProvider).saveRecords(records);
    _replace(records: records);
  }

  Future<bool> showTest() async {
    var permission = state.permission;
    if (permission != NotificationPermissionStatus.granted) {
      permission = await requestPermission();
    }
    if (permission != NotificationPermissionStatus.granted) return false;
    final record = ref
        .read(notificationRuleEngineProvider)
        .testNotification(ref.read(notificationClockProvider).nowUtc());
    await ref
        .read(localNotificationProvider)
        .showTest(record, state.preferences);
    final records = [
      record,
      ...state.records.where((value) => value.id != record.id),
    ];
    await ref.read(notificationStoreProvider).saveRecords(records);
    state = NotificationCenterState(
      status: NotificationCenterStatus.ready,
      records: records,
      preferences: state.preferences,
      permission: permission,
      remoteConfigured: state.remoteConfigured,
      message: 'Prueba solicitada a Android; no representa un evento real.',
    );
    return true;
  }

  Future<void> updatePreferences(AlertPreferences preferences) async {
    await ref.read(notificationStoreProvider).savePreferences(preferences);
    final result = await _coordinator.reconcile(
      state.records,
      preferences,
      state.permission,
    );
    state = NotificationCenterState(
      status: NotificationCenterStatus.ready,
      records: result.records,
      preferences: preferences,
      permission: state.permission,
      remoteConfigured: state.remoteConfigured,
      message: 'Preferencias guardadas.',
    );
  }

  Future<bool> setRemoteEnabled(bool enabled) async {
    final remote = ref.read(remoteNotificationProvider);
    var activated = false;
    if (enabled) {
      activated = await remote.registerVoluntarily();
    } else {
      await remote.revoke();
    }
    final preferences = state.preferences.copyWith(
      remoteEnabled: enabled && activated,
    );
    await updatePreferences(preferences);
    return activated;
  }

  void _replace({List<NotificationRecord>? records, String? message}) {
    state = NotificationCenterState(
      status: NotificationCenterStatus.ready,
      records: records ?? state.records,
      preferences: state.preferences,
      permission: state.permission,
      remoteConfigured: state.remoteConfigured,
      message: message,
    );
  }
}
