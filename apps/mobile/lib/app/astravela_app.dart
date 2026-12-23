import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/app_theme.dart';
import 'app_router.dart';
import 'app_settings.dart';

class AstravelaApp extends ConsumerWidget {
  const AstravelaApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
