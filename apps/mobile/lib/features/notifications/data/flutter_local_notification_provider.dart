import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/notification_models.dart';
import '../domain/notification_services.dart';

class NotificationTapBridge {
  NotificationTapBridge._();

  static final _controller = StreamController<NotificationDeepLink>.broadcast();
  static Stream<NotificationDeepLink> get links => _controller.stream;

  static void emit(String? raw) {
    final link = NotificationDeepLink.parse(raw);
    if (link != null) _controller.add(link);
  }
}

class FlutterLocalNotificationProvider implements LocalNotificationProvider {
  FlutterLocalNotificationProvider([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        NotificationTapBridge.emit(response.payload);
      },
    );
    _initialized = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      NotificationTapBridge.emit(launch?.notificationResponse?.payload);
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    await initialize();
    final enabled = await _android?.areNotificationsEnabled();
    if (enabled == null) return NotificationPermissionStatus.unavailable;
    return enabled
        ? NotificationPermissionStatus.granted
        : NotificationPermissionStatus.disabledBySystem;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    await initialize();
    final granted = await _android?.requestNotificationsPermission();
    if (granted == null) return permissionStatus();
    return granted
        ? NotificationPermissionStatus.granted
        : NotificationPermissionStatus.denied;
  }

  @override
  Future<void> schedule(
    NotificationRecord record,
    AlertPreferences preferences,
  ) async {
    await initialize();
    await _plugin.zonedSchedule(
      id: record.platformId,
      title: record.title,
      body: record.body,
      scheduledDate: tz.TZDateTime.from(record.scheduledAtUtc, tz.UTC),
      notificationDetails: _details(record, preferences),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: record.deepLink.value,
    );
  }

  @override
  Future<void> showTest(
    NotificationRecord record,
    AlertPreferences preferences,
  ) async {
    await initialize();
    await _plugin.show(
      id: record.platformId,
      title: record.title,
      body: record.body,
      notificationDetails: _details(record, preferences),
      payload: record.deepLink.value,
    );
  }

  NotificationDetails _details(
    NotificationRecord record,
    AlertPreferences preferences,
  ) => NotificationDetails(
    android: AndroidNotificationDetails(
      'astravela_${record.priority.name}',
      'Alertas astronómicas ${record.priority.name}',
      channelDescription: 'Recordatorios locales elegidos por el usuario.',
      importance: switch (record.priority) {
        NotificationPriority.low => Importance.low,
        NotificationPriority.normal => Importance.defaultImportance,
        NotificationPriority.high => Importance.high,
      },
      priority: switch (record.priority) {
        NotificationPriority.low => Priority.low,
        NotificationPriority.normal => Priority.defaultPriority,
        NotificationPriority.high => Priority.high,
      },
      playSound: preferences.sound,
      enableVibration: preferences.vibration,
    ),
  );

  @override
  Future<void> cancel(int platformId) async {
    await initialize();
    await _plugin.cancel(id: platformId);
  }

  @override
  Future<List<PendingPlatformNotification>> pending() async {
    await initialize();
    final requests = await _plugin.pendingNotificationRequests();
    return requests
        .map((value) => PendingPlatformNotification(value.id, value.payload))
        .toList(growable: false);
  }
}
