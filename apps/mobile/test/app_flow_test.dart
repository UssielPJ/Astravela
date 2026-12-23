import 'package:astravela/app/app_router.dart';
import 'package:astravela/app/astravela_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => appRouter.go('/inicio'));

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AstravelaApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('home exposes demo provenance and five destinations', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.textContaining('DATOS DE DEMOSTRACIÓN'), findsWidgets);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Géminidas sobre el horizonte'), findsOneWidget);
  });

  testWidgets('hour selector updates score and metrics coherently', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('84'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('home-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hour-0')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('home-scroll')),
      const Offset(0, 700),
    );
    await tester.pumpAndSettle();
    expect(find.text('58'), findsOneWidget);
    expect(find.text('36%'), findsOneWidget);
    expect(find.text('Parcial'), findsOneWidget);
  });

  testWidgets('event call to action opens repository-backed detail', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('explore-event')));
    await tester.pumpAndSettle();
    expect(find.text('Detalle del fenómeno'), findsOneWidget);
    expect(find.text('Fixture local Astravela'), findsOneWidget);
    expect(find.textContaining('motor pendiente'), findsOneWidget);
  });

  testWidgets('tabs navigate to explicit preliminary state', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Eventos').last);
    await tester.pumpAndSettle();
    expect(find.text('VISTA PRELIMINAR · DEMO'), findsOneWidget);
  });

  testWidgets('profile controls red and reduced-motion modes', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Perfil').last);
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
}
