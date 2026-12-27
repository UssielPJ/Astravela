import 'dart:convert';

import '../../../core/storage/key_value_store.dart';
import '../domain/notification_models.dart';

class NotificationStore {
  NotificationStore(this._store);

  static const _recordsKey = 'notifications.records.v1';
  static const _preferencesKey = 'notifications.preferences.v1';
  static const _permissionRequestedKey =
      'notifications.permission-requested.v1';
  final KeyValueStore _store;

  Future<List<NotificationRecord>> loadRecords() async {
    final raw = await _store.readString(_recordsKey);
    if (raw == null) return const [];
    try {
      final values = (jsonDecode(raw) as List).whereType<Map>().map(
        (value) => NotificationRecord.fromJson(value.cast<String, Object?>()),
      );
      return List.unmodifiable(values);
    } on Object {
      return const [];
    }
  }

  Future<void> saveRecords(List<NotificationRecord> records) =>
      _store.writeString(
        _recordsKey,
        encodeNotificationRecords(records.take(200).toList()),
      );

  Future<AlertPreferences> loadPreferences() async {
    final raw = await _store.readString(_preferencesKey);
    if (raw == null) return const AlertPreferences();
    try {
      return AlertPreferences.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } on Object {
      return const AlertPreferences();
    }
  }

  Future<void> savePreferences(AlertPreferences preferences) =>
      _store.writeString(_preferencesKey, jsonEncode(preferences.toJson()));

  Future<bool> permissionWasRequested() async =>
      await _store.readString(_permissionRequestedKey) == 'true';

  Future<void> markPermissionRequested() =>
      _store.writeString(_permissionRequestedKey, 'true');

  Future<void> clear() async {
    await _store.remove(_recordsKey);
    await _store.remove(_preferencesKey);
    await _store.remove(_permissionRequestedKey);
  }
}
