import 'package:astravela/features/astro_score/domain/astro_score.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unknown factors do not become zero or silently penalize score', () {
    const method = AstroScoreV0();
    final result = method.evaluate(const [
      AstroScoreFactor(
        id: 'cloud_layers',
        favorableFraction: .8,
        weight: .45,
        isAvailable: true,
      ),
      AstroScoreFactor(
        id: 'astronomical_darkness',
        favorableFraction: 0,
        weight: .20,
        isAvailable: false,
      ),
    ]);
    expect(result.value, 80);
    expect(result.coverageFraction, .45);
    expect(result.isPartial, isTrue);
    expect(result.canReplaceDemo, isFalse);
  });

  test('no available factors yields unknown, never a synthetic zero', () {
    const method = AstroScoreV0();
    final result = method.evaluate(const [
      AstroScoreFactor(
        id: 'moon_interference',
        favorableFraction: 0,
        weight: .15,
        isAvailable: false,
      ),
    ]);
    expect(result.value, isNull);
    expect(result.canReplaceDemo, isFalse);
  });
}
