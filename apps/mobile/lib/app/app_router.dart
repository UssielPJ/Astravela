import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/event_detail/presentation/event_detail_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/shared/presentation/preview_screen.dart';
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
          builder: (context, state) => const PreviewScreen(
            title: 'Eventos',
            icon: Icons.calendar_month_outlined,
            description: 'Calendario científico, filtros y visibilidad local. Esta vertical todavía usa contenido de demostración.',
          ),
        ),
        GoRoute(
          path: '/cielo',
          builder: (context, state) => const PreviewScreen(
            title: 'Cielo',
            icon: Icons.blur_circular,
            description: 'Planetario y orientación con sensores. No se muestran posiciones calculadas hasta integrar y validar un motor astronómico.',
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
      builder: (context, state) => const PreviewScreen(
        title: 'Pronóstico',
        icon: Icons.query_stats,
        description: 'Factores de observación basados en fixtures DEMO; sin consulta meteorológica externa.',
      ),
    ),
    GoRoute(
      path: '/brujula',
      builder: (context, state) => const PreviewScreen(
        title: 'Brújula',
        icon: Icons.explore_outlined,
        description: 'Instrumento preliminar. Los sensores y el norte verdadero no están activados en esta fase.',
      ),
    ),
  ],
);
