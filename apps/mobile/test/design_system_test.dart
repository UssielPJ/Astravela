import 'package:astravela/design_system/app_theme.dart';
import 'package:astravela/features/nasa/presentation/nasa_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('V2.2 theme exposes exact visual tokens and local type families', () {
    final theme = buildAstravelaTheme(redMode: false);
    final tokens = theme.extension<AstravelaTokens>()!;

    expect(tokens.surface, const Color(0xFF07080C));
    expect(tokens.bandA, const Color(0xFF0B0D13));
    expect(tokens.bandB, const Color(0xFF0E1118));
    expect(tokens.brass, const Color(0xFFD4B475));
    expect(tokens.text, const Color(0xFFF2EFE9));
    expect(tokens.muted, const Color(0xFF9A968E));
    expect(tokens.outline, const Color(0xFF25231F));
    expect(theme.textTheme.headlineLarge?.fontFamily, 'InstrumentSerif');
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(theme.textTheme.titleLarge?.fontFamily, 'JetBrainsMono');
    expect(
      (theme.cardTheme.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.zero,
    );
  });

  test('red mode keeps semantics while replacing the visual token set', () {
    final normal = buildAstravelaTheme(redMode: false)
        .extension<AstravelaTokens>()!;
    final red = buildAstravelaTheme(redMode: true)
        .extension<AstravelaTokens>()!;

    expect(normal.redMode, isFalse);
    expect(red.redMode, isTrue);
    expect(red.surface, const Color(0xFF090303));
    expect(red.brass, const Color(0xFFE06A61));
    expect(red.text, isNot(normal.text));
  });

  testWidgets('NASA renders honest no-data states at 2x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAstravelaTheme(redMode: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const NasaScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Datos científicos bajo demanda'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('nasa-load')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('nasa-load')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
