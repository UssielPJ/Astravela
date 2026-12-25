import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/event_detail/presentation/event_detail_screen.dart';
import '../features/compass/presentation/compass_screen.dart';
import '../features/events/presentation/events_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/sky_map/presentation/sky_map_screen.dart';
import '../features/shared/presentation/preview_screen.dart';
import '../features/weather/presentation/forecast_screen.dart';
import 'app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/inicio',
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/inicio',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/eventos',
          builder: (context, state) => const EventsScreen(),
        ),
        GoRoute(
          path: '/cielo',
          builder: (context, state) => SkyMapScreen(
            initialObjectId: state.uri.queryParameters['object'],
            initialUtc: DateTime.tryParse(
              state.uri.queryParameters['at'] ?? '',
            ),
          ),
        ),
        GoRoute(
          path: '/mapas',
          builder: (context, state) => const PreviewScreen(
            title: 'Mapas',
            icon: Icons.map_outlined,
            description: 'Contaminación lumínica y lugares de observación. No hay tiles ni datos de seguridad de acceso en esta demo.',
          ),
        ),
        GoRoute(
          path: '/perfil',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/evento/:id',
      builder: (context, state) =>
          EventDetailScreen(eventId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/alertas',
      builder: (context, state) => const PreviewScreen(
        title: 'Alertas',
        icon: Icons.notifications_active_outlined,
        description: 'Configuración preliminar. No hay notificaciones programadas ni permisos solicitados.',
      ),
    ),
    GoRoute(
      path: '/pronostico',
      builder: (context, state) => const ForecastScreen(),
    ),
    GoRoute(
      path: '/brujula',
      builder: (context, state) => CompassScreen(
        initialObjectId: state.uri.queryParameters['object'],
        initialUtc: DateTime.tryParse(state.uri.queryParameters['at'] ?? ''),
      ),
    ),
  ],
);
