import 'dart:io';

import 'package:astravela/app/app_router.dart';
import 'package:astravela/app/astravela_app.dart';
import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/core/domain/data_provenance.dart';
import 'package:astravela/features/home/application/home_controller.dart';
import 'package:astravela/features/location/data/location_repository.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:astravela/features/notifications/application/notification_controller.dart';
import 'package:astravela/features/notifications/domain/notification_models.dart';
import 'package:astravela/features/notifications/domain/notification_services.dart';
import 'package:astravela/features/sky_map/application/sky_map_controller.dart';
import 'package:astravela/features/sky_map/data/star_catalog_repository.dart';
import 'package:astravela/features/sky_map/domain/star_catalog.dart';
import 'package:astravela/features/weather/data/weather_repository.dart';
import 'package:astravela/features/weather/domain/weather_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => appRouter.go('/inicio'));

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
          localNotificationProvider.overrideWithValue(
            _FakeNotificationProvider(),
          ),
        ],
        child: const AstravelaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'home exposes verified event, demo separation and five destinations',
    (tester) async {
      await pumpApp(tester);
      expect(find.textContaining('Datos de demostración'), findsWidgets);
      for (final destination in ['inicio', 'mapa', 'luz', 'nasa', 'agenda']) {
        expect(find.byKey(Key('primary-nav-$destination')), findsOneWidget);
      }
    },
  );

  testWidgets('hour selector updates score and metrics coherently', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('score-value')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('84'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('hour-0')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('hour-0')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('score-value')),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('58'), findsOneWidget);
    expect(find.textContaining('36%'), findsWidgets);
  });

  testWidgets('event call to action opens repository-backed detail', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('explore-event')));
    await tester.pumpAndSettle();
    expect(find.text('Detalle del fenómeno'), findsOneWidget);
    expect(find.textContaining('Cálculo local Meeus'), findsOneWidget);
    expect(find.text('Crear o modificar recordatorio'), findsOneWidget);
  });

  testWidgets('events tab opens functional calendar', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('primary-nav-agenda')));
    await tester.pumpAndSettle();
    expect(find.text('Calendario Celeste'), findsOneWidget);
    await tester.tap(find.byKey(const Key('agenda-filters')));
    await tester.pumpAndSettle();
    expect(find.text('Fases lunares'), findsOneWidget);
  });

  testWidgets('NASA destination waits for explicit provider loading', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('primary-nav-nasa')));
    await tester.pumpAndSettle();
    expect(find.text('NASA y órbita terrestre'), findsOneWidget);
    expect(find.text('Datos científicos bajo demanda'), findsOneWidget);
    expect(find.byKey(const Key('nasa-load')), findsOneWidget);
  });

  testWidgets(
    'notification centre requests permission only after test action',
    (tester) async {
      final provider = _FakeNotificationProvider();
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
            localNotificationProvider.overrideWithValue(provider),
          ],
          child: const AstravelaApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(provider.permissionRequests, 0);
      await tester.tap(find.byTooltip('Alertas'));
      await tester.pumpAndSettle();
      expect(find.text('Centro de alertas'), findsOneWidget);
      expect(provider.permissionRequests, 0);
      await tester.tap(find.text('Enviar prueba local'));
      await tester.pumpAndSettle();
      expect(provider.permissionRequests, 1);
      expect(provider.testsShown, 1);
      expect(
        find.textContaining('no representa un evento real'),
        findsOneWidget,
      );
    },
  );

  testWidgets('profile controls red and reduced-motion modes', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('red-mode-toggle')));
    await tester.tap(find.byKey(const Key('reduce-motion-toggle')));
    await tester.pumpAndSettle();
    final red = tester.widget<SwitchListTile>(
      find.byKey(const Key('red-mode-toggle')),
    );
    final reduced = tester.widget<SwitchListTile>(
      find.byKey(const Key('reduce-motion-toggle')),
    );
    expect(red.value, isTrue);
    expect(reduced.value, isTrue);
  });

  testWidgets('offline sky map supports deep links, search and layers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const location = ObserverLocation(
      id: 'monterrey-test',
      label: 'Monterrey, Nuevo León',
      latitudeDegrees: 25.6866,
      longitudeDegrees: -100.3161,
      elevationMeters: 540,
      ianaTimeZone: 'America/Monterrey',
    );
    final catalog = StarCatalog.decode(
      File('assets/catalogs/bright_stars_v1.json').readAsStringSync(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
          locationRepositoryProvider.overrideWithValue(
            _SelectedLocationRepository(location),
          ),
          starCatalogRepositoryProvider.overrideWithValue(
            _FixtureStarCatalogRepository(catalog),
          ),
        ],
        child: const AstravelaApp(),
      ),
    );
    appRouter.go('/cielo?object=body:jupiter&at=2027-01-15T03%3A00%3A00.000Z');
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byKey(const Key('sky-map-gesture-area')).evaluate().isNotEmpty) {
        break;
      }
    }
    await tester.pump(const Duration(milliseconds: 300));

    if (find.byKey(const Key('sky-map-gesture-area')).evaluate().isEmpty) {
      final visibleText = tester
          .widgetList<Text>(find.byType(Text))
          .map((value) => value.data)
          .whereType<String>()
          .join(' | ');
      fail('Sky map did not become ready. Visible text: $visibleText');
    }
    expect(find.byKey(const Key('sky-map-gesture-area')), findsOneWidget);
    expect(find.text('Júpiter'), findsOneWidget);
    expect(find.textContaining('2027-01-15T03:00:00.000Z UTC'), findsOneWidget);

    await tester.tap(find.byTooltip('Buscar objeto'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Orión'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('sky-search-field')), 'Sirius');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sirius'), findsWidgets);
    await tester.tap(find.text('Sirius').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('HR 2491'), findsWidgets);

    await tester.tap(find.byTooltip('Capas'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Capas astronómicas'), findsOneWidget);
    expect(find.text('Límites oficiales IAU'), findsOneWidget);
  });

  testWidgets('forecast hour selection synchronizes real weather metrics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const location = ObserverLocation(
      id: 'selected-location',
      label: 'Localidad seleccionada',
      latitudeDegrees: 25,
      longitudeDegrees: -100,
      ianaTimeZone: 'America/Monterrey',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
          locationRepositoryProvider.overrideWithValue(
            _SelectedLocationRepository(location),
          ),
          weatherRepositoryProvider.overrideWithValue(
            _FixtureWeatherRepository(location.id),
          ),
        ],
        child: const AstravelaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('PRONÓSTICO ACTUALIZADO'), findsOneWidget);
    expect(find.textContaining('Astronomía CALCULADA'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('score-value')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('13.0 °C'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('hour-0')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hour-0')));
    await tester.pumpAndSettle();
    for (var attempt = 0; attempt < 8; attempt++) {
      if (find.text('10.0 °C').evaluate().isNotEmpty) break;
      await tester.drag(
        find.byKey(const Key('home-scroll')),
        const Offset(0, 400),
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('10.0 °C'), findsOneWidget);
    expect(find.textContaining('10%'), findsWidgets);
    await tester.ensureVisible(find.text('Detalles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Detalles'));
    await tester.pumpAndSettle();
    expect(find.text('PRONÓSTICO Y ASTRONOMÍA'), findsOneWidget);
    expect(
      find.textContaining('Clima PRONOSTICADO por Open-Meteo'),
      findsOneWidget,
    );
  });
}

class _SelectedLocationRepository implements LocationRepository {
  _SelectedLocationRepository(this.location);

  final ObserverLocation location;

  @override
  Future<void> clear() async {}

  @override
  Future<ObserverLocation?> currentLocation() async => location;

  @override
  Future<List<ObserverLocation>> search(String query) async => [location];

  @override
  Future<void> select(ObserverLocation location) async {}
}

class _FixtureStarCatalogRepository implements StarCatalogRepository {
  const _FixtureStarCatalogRepository(this.catalog);
  final StarCatalog catalog;

  @override
  Future<StarCatalog> load() async => catalog;
}

class _FakeNotificationProvider implements LocalNotificationProvider {
  var permissionRequests = 0;
  var testsShown = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionStatus> permissionStatus() async =>
      NotificationPermissionStatus.disabledBySystem;

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    permissionRequests++;
    return NotificationPermissionStatus.granted;
  }

  @override
  Future<void> schedule(
    NotificationRecord record,
    AlertPreferences preferences,
  ) async {}

  @override
  Future<void> cancel(int platformId) async {}

  @override
  Future<List<PendingPlatformNotification>> pending() async => const [];

  @override
  Future<void> showTest(
    NotificationRecord record,
    AlertPreferences preferences,
  ) async {
    testsShown++;
  }
}

class _FixtureWeatherRepository implements WeatherRepository {
  _FixtureWeatherRepository(this.locationId);

  final String locationId;

  @override
  Future<WeatherLoadResult> load(
    ObserverLocation location, {
    bool forceRefresh = false,
  }) async {
    final start = DateTime.now().toUtc();
    final retrieved = DateTime.now().toUtc();
    return WeatherLoadResult(
      freshness: WeatherFreshness.live,
      forecast: WeatherForecast(
        locationId: locationId,
        hours: List.generate(
          6,
          (index) => WeatherHour(
            atUtc: start.add(Duration(hours: index)),
            temperatureCelsius: 10 + index.toDouble(),
            relativeHumidityPercent: 60 + index.toDouble(),
            cloudCoverPercent: 10 + index.toDouble(),
            cloudCoverLowPercent: 4,
            cloudCoverMidPercent: 3,
            cloudCoverHighPercent: 3,
            windSpeedKph: 8,
            windDirectionDegrees: 120,
            precipitationMillimeters: 0,
            visibilityMeters: 20000,
            dewPointCelsius: 5,
          ),
        ),
        provenance: DataProvenance(
          sourceName: 'Open-Meteo',
          sourceUrl: Uri.parse('https://open-meteo.com/'),
          retrievedAt: retrieved,
          validUntil: retrieved.add(const Duration(minutes: 90)),
          kind: DataKind.forecast,
          quality: DataQuality.estimated,
        ),
      ),
    );
  }
}
