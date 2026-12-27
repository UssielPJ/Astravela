import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../domain/notification_services.dart';

/// Opt-in bridge only. Astravela never initializes Firebase at startup.
/// A configured Firebase app must be supplied by a future authorized build.
class FirebaseRemoteNotificationProvider implements RemoteNotificationProvider {
  const FirebaseRemoteNotificationProvider();

  @override
  bool get isConfigured => Firebase.apps.isNotEmpty;

  @override
  Future<bool> registerVoluntarily() async {
    if (!isConfigured) return false;
    await FirebaseMessaging.instance.register();
    return true;
  }

  @override
  Future<void> revoke() async {
    if (!isConfigured) return;
    await FirebaseMessaging.instance.unregister();
  }
}
