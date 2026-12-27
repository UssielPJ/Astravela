import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/app_theme.dart';
import '../features/notifications/data/flutter_local_notification_provider.dart';
import 'app_router.dart';
import 'app_settings.dart';

class AstravelaApp extends ConsumerStatefulWidget {
  const AstravelaApp({super.key});

  @override
  ConsumerState<AstravelaApp> createState() => _AstravelaAppState();
}

class _AstravelaAppState extends ConsumerState<AstravelaApp> {
  StreamSubscription? _notificationLinks;

  @override
  void initState() {
    super.initState();
    _notificationLinks = NotificationTapBridge.links.listen(
      (link) => appRouter.go(link.value),
    );
  }

  @override
  void dispose() {
    _notificationLinks?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    return MaterialApp.router(
      title: 'Astravela · Demo',
      debugShowCheckedModeBanner: false,
      theme: buildAstravelaTheme(redMode: settings.redMode),
      routerConfig: appRouter,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: settings.reduceMotion),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
