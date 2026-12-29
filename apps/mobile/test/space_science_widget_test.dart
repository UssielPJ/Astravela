import 'package:astravela/design_system/app_theme.dart';
import 'package:astravela/features/nasa/application/nasa_controller.dart';
import 'package:astravela/features/nasa/domain/space_models.dart';
import 'package:astravela/features/nasa/presentation/nasa_screen.dart';
import 'package:astravela/features/nasa/presentation/space_detail_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('APOD archive opens original media detail at 2x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const NasaScreen()),
        GoRoute(
          path: '/nasa/apod/:date',
          builder: (_, state) =>
              ApodDetailScreen(dateId: state.pathParameters['date']!),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [nasaControllerProvider.overrideWith(_LoadedNasa.new)],
        child: MaterialApp.router(
          theme: buildAstravelaTheme(redMode: false),
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Test publication'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test publication'));
    await tester.pumpAndSettle();
    expect(find.text('NASA APOD'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('DERECHOS Y CRÉDITOS'), 200);
    expect(find.textContaining('Crédito: Test author'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'direct detail without loaded records is explicitly unavailable',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAstravelaTheme(redMode: true),
            home: const NeoDetailScreen(designation: 'missing'),
          ),
        ),
      );
      expect(find.text('Objeto no disponible'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

class _LoadedNasa extends NasaController {
  @override
  NasaState build() => NasaState(
    status: NasaLoadStatus.ready,
    apodFreshness: SpaceFreshness.cached,
    apodPage: 1,
    apodTotalPages: 1,
    apodItems: [
      ApodEntry(
        id: 1,
        date: DateTime.utc(2026, 12, 28),
        title: 'Test publication',
        permalink: Uri.parse('https://science.nasa.gov/test'),
        mediaType: ApodMediaType.video,
        explanation: 'Original fixture text for the media detail.',
        credit: 'Test author',
      ),
    ],
  );
}
