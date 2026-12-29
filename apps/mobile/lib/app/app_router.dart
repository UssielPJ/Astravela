import 'package:go_router/go_router.dart';

import '../features/event_detail/presentation/event_detail_screen.dart';
import '../features/compass/presentation/compass_screen.dart';
import '../features/events/presentation/events_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/maps/presentation/maps_screen.dart';
import '../features/nasa/presentation/nasa_screen.dart';
import '../features/nasa/presentation/space_detail_screens.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/location/domain/observer_location.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/sky_map/presentation/sky_map_screen.dart';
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
            initialObserver: _virtualObserver(state),
          ),
        ),
        GoRoute(
          path: '/mapas',
          builder: (context, state) => const MapsScreen(),
        ),
        GoRoute(path: '/nasa', builder: (context, state) => const NasaScreen()),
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
      builder: (context, state) => const NotificationsScreen(),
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
    GoRoute(
      path: '/nasa/apod/:date',
      builder: (context, state) =>
          ApodDetailScreen(dateId: state.pathParameters['date']!),
    ),
    GoRoute(
      path: '/nasa/iss',
      builder: (context, state) => const IssDetailScreen(),
    ),
    GoRoute(
      path: '/nasa/neo/:designation',
      builder: (context, state) =>
          NeoDetailScreen(designation: state.pathParameters['designation']!),
    ),
  ],
);

ObserverLocation? _virtualObserver(GoRouterState state) {
  final query = state.uri.queryParameters;
  final latitude = double.tryParse(query['virtualLat'] ?? '');
  final longitude = double.tryParse(query['virtualLon'] ?? '');
  final label = query['virtualName'];
  final timeZone = query['virtualTz'];
  if (latitude == null ||
      longitude == null ||
      label == null ||
      timeZone == null ||
      latitude < -90 ||
      latitude > 90 ||
      longitude < -180 ||
      longitude > 180) {
    return null;
  }
  return ObserverLocation(
    id: 'virtual-map-${latitude.toStringAsFixed(5)}:${longitude.toStringAsFixed(5)}',
    label: label,
    latitudeDegrees: latitude,
    longitudeDegrees: longitude,
    elevationMeters: double.tryParse(query['virtualElevation'] ?? ''),
    ianaTimeZone: timeZone,
  );
}
