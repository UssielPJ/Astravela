import 'package:astravela/features/home/data/observatory_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'fixture keeps explicit demo provenance and deterministic values',
    () async {
      final repository = FakeObservatoryRepository();
      final snapshot = await repository.loadHome();
      expect(snapshot.event.provenance.kind.name, 'demo');
      expect(snapshot.location.ianaTimeZone, 'Etc/UTC');
      expect(snapshot.hours.map((hour) => hour.score), [
        58,
        68,
        78,
        84,
        81,
        73,
      ]);
      expect(snapshot.objects, hasLength(3));
    },
  );

  test('unknown event is unavailable and never fabricated', () async {
    final repository = FakeObservatoryRepository();
    expect(await repository.findEvent('missing'), isNull);
  });
}
