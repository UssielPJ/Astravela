import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/features/events/application/events_controller.dart';
import 'package:astravela/features/events/data/event_repository.dart';
import 'package:astravela/features/events/domain/astronomical_event.dart';
import 'package:astravela/features/events/domain/lunar_phase_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('principal lunar phases', () {
    const calculator = LunarPhaseCalculator();
    final usno2027 = <PrincipalLunarPhase, List<DateTime>>{
      PrincipalLunarPhase.newMoon: [
        DateTime.utc(2027, 1, 7, 20, 24),
        DateTime.utc(2027, 3, 8, 9, 29),
        DateTime.utc(2027, 7, 4, 3, 2),
        DateTime.utc(2027, 12, 27, 20, 12),
      ],
      PrincipalLunarPhase.firstQuarter: [
        DateTime.utc(2027, 1, 15, 20, 34),
        DateTime.utc(2027, 4, 13, 22, 56),
        DateTime.utc(2027, 9, 7, 18, 31),
        DateTime.utc(2027, 12, 6, 5, 22),
      ],
      PrincipalLunarPhase.fullMoon: [
        DateTime.utc(2027, 1, 22, 12, 17),
        DateTime.utc(2027, 5, 20, 10, 59),
        DateTime.utc(2027, 8, 17, 7, 29),
        DateTime.utc(2027, 12, 13, 16, 9),
      ],
      PrincipalLunarPhase.lastQuarter: [
        DateTime.utc(2027, 1, 29, 10, 55),
        DateTime.utc(2027, 6, 27, 4, 54),
        DateTime.utc(2027, 10, 22, 17, 29),
        DateTime.utc(2027, 12, 20, 9, 11),
      ],
    };

    test('matches frozen USNO API v4.0.1 references across 2027', () {
      final calculated = calculator.between(
        DateTime.utc(2027),
        DateTime.utc(2028),
      );
      expect(calculated, hasLength(49));
      var maximumError = Duration.zero;
      for (final entry in usno2027.entries) {
        final matches = calculated
            .where((instant) => instant.phase == entry.key)
            .toList();
        for (final reference in entry.value) {
          final nearest = matches.reduce(
            (a, b) =>
                a.atUtc.difference(reference).abs() <
                    b.atUtc.difference(reference).abs()
                ? a
                : b,
          );
          final error = nearest.atUtc.difference(reference).abs();
          if (error > maximumError) maximumError = error;
          expect(error, lessThanOrEqualTo(const Duration(minutes: 2)));
        }
      }
      // ignore: avoid_print
      print('USNO lunar phase maximum sampled error: $maximumError');
    });
  });

  test('local provider emits stable IDs and USNO-matching seasons', () async {
    final provider = LocalCalculatedEventProvider(
      now: () => DateTime.utc(2026, 12, 23),
    );
    final first = await provider.eventsBetween(
      DateTime.utc(2027),
      DateTime.utc(2028),
    );
    final second = await provider.eventsBetween(
      DateTime.utc(2027),
      DateTime.utc(2028),
    );
    expect(
      first.events.map((event) => event.id),
      orderedEquals(second.events.map((event) => event.id)),
    );
    expect(
      first.events.map((event) => event.id).toSet(),
      hasLength(first.events.length),
    );

    final seasonReferences = [
      DateTime.utc(2027, 3, 20, 20, 25),
      DateTime.utc(2027, 6, 21, 14, 11),
      DateTime.utc(2027, 9, 23, 6, 2),
      DateTime.utc(2027, 12, 22, 2, 42),
    ];
    final seasons = first.events
        .where((event) => event.type == AstronomicalEventType.season)
        .toList();
    expect(seasons, hasLength(4));
    for (var index = 0; index < seasons.length; index++) {
      expect(
        seasons[index].maximumUtc.difference(seasonReferences[index]).abs(),
        lessThanOrEqualTo(const Duration(minutes: 2)),
      );
    }
  });

  test(
    'cache survives an unavailable provider and preserves ordering',
    () async {
      final store = MemoryKeyValueStore();
      final start = DateTime.utc(2027);
      final end = DateTime.utc(2027, 5);
      final online = CachedEventRepository([
        LocalCalculatedEventProvider(now: () => DateTime.utc(2026, 12, 23)),
      ], store);
      final loaded = await online.query(start, end);
      expect(loaded.events, isNotEmpty);
      expect(loaded.isStale, isFalse);
      expect(
        loaded.events.map((event) => event.sortInstantUtc),
        orderedEquals(
          loaded.events.map((event) => event.sortInstantUtc).toList()..sort(),
        ),
      );

      final offline = CachedEventRepository([_FailingProvider()], store);
      final fallback = await offline.query(start, end);
      expect(fallback.events, hasLength(loaded.events.length));
      expect(fallback.isStale, isTrue);
      expect(fallback.providerErrors, hasLength(1));
    },
  );

  test(
    'favorites persist without storing event or location payloads',
    () async {
      final store = MemoryKeyValueStore();
      final favorites = FavoriteEventStore(store);
      expect(await favorites.load(), isEmpty);
      expect(await favorites.toggle('event:1'), contains('event:1'));
      expect(await FavoriteEventStore(store).load(), contains('event:1'));
      expect(await favorites.toggle('event:1'), isEmpty);
    },
  );

  test(
    'event JSON preserves optional subtype payload and provenance',
    () async {
      final result = await LocalCalculatedEventProvider(
        now: () => DateTime.utc(2026, 12, 23),
      ).eventsBetween(DateTime.utc(2027, 1), DateTime.utc(2027, 2));
      final event = result.events.first;
      final restored = AstronomicalEvent.fromJson(event.toJson());
      expect(restored.id, event.id);
      expect(restored.details, isA<LunarPhaseEventDetails>());
      expect(restored.provenance.kind, event.provenance.kind);
      expect(restored.maximumUtc, event.maximumUtc);
    },
  );

  test('newer cancellation replaces a semantic duplicate', () async {
    final generated = await LocalCalculatedEventProvider(
      now: () => DateTime.utc(2026, 12, 23),
    ).eventsBetween(DateTime.utc(2027, 1), DateTime.utc(2027, 2));
    final original = generated.events.first;
    final json = Map<String, Object?>.from(original.toJson())
      ..['id'] = 'external:replacement'
      ..['status'] = AstronomicalEventStatus.cancelled.name
      ..['sourceUpdatedAt'] = original.sourceUpdatedAt
          .add(const Duration(hours: 1))
          .toIso8601String();
    final replacement = AstronomicalEvent.fromJson(json);
    final merged = CachedEventRepository.mergeEvents([original, replacement]);
    expect(merged, hasLength(1));
    expect(merged.single.id, replacement.id);
    expect(merged.single.status, AstronomicalEventStatus.cancelled);
  });

  test('search, category and local relevance filters compose', () async {
    final generated = await LocalCalculatedEventProvider(
      now: () => DateTime.utc(2026, 12, 23),
    ).eventsBetween(DateTime.utc(2027, 1), DateTime.utc(2027, 5));
    final state = EventsState(
      status: EventsStatus.ready,
      events: generated.events,
      query: 'luna llena',
      typeFilter: AstronomicalEventType.lunarPhase,
    );
    expect(state.filteredEvents, isNotEmpty);
    expect(
      state.filteredEvents.every(
        (event) =>
            event.type == AstronomicalEventType.lunarPhase &&
            event.title == 'Luna llena',
      ),
      isTrue,
    );
    expect(state.copyWith(localOnly: true).filteredEvents, isEmpty);
  });
}

class _FailingProvider implements AstronomicalEventProvider {
  @override
  String get providerId => 'unavailable-test-provider';

  @override
  Future<EventProviderResult> eventsBetween(
    DateTime startUtc,
    DateTime endUtc,
  ) => throw Exception('provider unavailable');
}
