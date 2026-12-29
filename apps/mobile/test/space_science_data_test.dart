import 'dart:async';
import 'dart:convert';

import 'package:astravela/core/network/resilient_http_client.dart';
import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:astravela/features/nasa/data/apod_repository.dart';
import 'package:astravela/features/nasa/data/iss_repository.dart';
import 'package:astravela/features/nasa/data/neo_repository.dart';
import 'package:astravela/features/nasa/domain/space_models.dart';
import 'package:astravela/features/nasa/application/nasa_controller.dart';
import 'package:astravela/features/home/application/home_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final referenceInstant = DateTime.utc(2026, 12, 28, 12);

  test(
    'controller requests nothing on creation and isolates provider failures',
    () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        if (request.url.host == 'science.nasa.gov') {
          return http.Response(jsonEncode([_apodImage]), 200);
        }
        return http.Response('unavailable', 403);
      });
      final container = ProviderContainer(
        overrides: [
          rawHttpClientProvider.overrideWithValue(client),
          keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
        ],
      );
      addTearDown(container.dispose);
      expect(
        container.read(nasaControllerProvider).status,
        NasaLoadStatus.idle,
      );
      expect(calls, 0);
      final controller = container.read(nasaControllerProvider.notifier);
      await Future.wait([controller.loadAll(), controller.loadAll()]);
      final state = container.read(nasaControllerProvider);
      expect(calls, 3);
      expect(state.status, NasaLoadStatus.ready);
      expect(state.apodItems, hasLength(1));
      expect(state.iss, isNull);
      expect(state.issError, isNotNull);
      expect(state.neoError, isNotNull);
    },
  );

  group('NASA APOD WordPress', () {
    test('parses current image schema, provenance and date as UTC', () async {
      final repository = CachedApodRepository(
        ResilientHttpClient(
          MockClient((request) async {
            expect(request.url.host, 'science.nasa.gov');
            expect(request.url.path, '/wp-json/wp/v2/apod-basic');
            expect(request.url.queryParameters['per_page'], '10');
            expect(request.headers['user-agent'], contains('Astravela'));
            return http.Response(
              jsonEncode([_apodImage]),
              200,
              headers: {'x-wp-totalpages': '42'},
            );
          }),
        ),
        MemoryKeyValueStore(),
        now: () => referenceInstant,
      );

      final result = await repository.loadPage();

      expect(result.freshness, SpaceFreshness.live);
      expect(result.value.totalPages, 42);
      final item = result.value.items.single;
      expect(item.date, DateTime.utc(2026, 12, 28));
      expect(item.title, 'A & B');
      expect(item.explanation, 'Original English explanation.');
      expect(item.mediaType, ApodMediaType.image);
      expect(item.mediaUrl, Uri.https('apod.nasa.gov', '/image.jpg'));
      expect(item.permalink.host, 'science.nasa.gov');
    });

    test(
      'fresh page cache deduplicates requests and stale cache survives',
      () async {
        var calls = 0;
        final store = MemoryKeyValueStore();
        final online = CachedApodRepository(
          ResilientHttpClient(
            MockClient((_) async {
              calls += 1;
              return http.Response(jsonEncode([_apodImage]), 200);
            }),
          ),
          store,
          now: () => referenceInstant,
        );
        expect((await online.loadPage()).freshness, SpaceFreshness.live);
        expect((await online.loadPage()).freshness, SpaceFreshness.cached);
        expect(calls, 1);

        final offline = CachedApodRepository(
          ResilientHttpClient(
            MockClient((_) async => throw http.ClientException('offline')),
            maxAttempts: 1,
          ),
          store,
          now: () => referenceInstant.add(const Duration(hours: 7)),
        );
        final recovered = await offline.loadPage();
        expect(recovered.freshness, SpaceFreshness.stale);
        expect(recovered.refreshError, isNotEmpty);
        expect(recovered.value.items.single.stableId, '2026-12-28');
      },
    );

    test(
      'keeps unsupported media explicit and rejects insecure links',
      () async {
        final video = Map<String, Object?>.from(_apodImage)
          ..['media_type'] = 'video'
          ..remove('hdurl');
        final repository = CachedApodRepository(
          ResilientHttpClient(
            MockClient((_) async => http.Response(jsonEncode([video]), 200)),
          ),
          MemoryKeyValueStore(),
          now: () => referenceInstant,
        );
        final entry = (await repository.loadPage()).value.items.single;
        expect(entry.mediaType, ApodMediaType.video);
        expect(entry.mediaUrl, isNull);

        video['permalink'] = 'http://example.test/not-secure';
        final invalid = CachedApodRepository(
          ResilientHttpClient(
            MockClient((_) async => http.Response(jsonEncode([video]), 200)),
          ),
          MemoryKeyValueStore(),
          now: () => referenceInstant,
        );
        expect(
          () => invalid.loadPage(),
          throwsA(
            isA<SpaceDataException>().having(
              (error) => error.kind,
              'kind',
              SpaceFailureKind.invalidPayload,
            ),
          ),
        );
      },
    );
  });

  group('CelesTrak OMM and SGP4', () {
    test('forced refresh respects two-hour cache and stale fallback', () async {
      var calls = 0;
      var clock = referenceInstant;
      final repository = CachedCelestrakIssRepository(
        ResilientHttpClient(
          MockClient((request) async {
            calls++;
            expect(request.url.queryParameters, {
              'CATNR': '25544',
              'FORMAT': 'CSV',
            });
            if (calls > 1) return http.Response('limited', 429);
            return http.Response(_issCsv, 200);
          }),
          maxAttempts: 1,
        ),
        MemoryKeyValueStore(),
        now: () => clock,
      );
      expect((await repository.loadElements()).freshness, SpaceFreshness.live);
      expect(
        (await repository.loadElements(forceRefresh: true)).freshness,
        SpaceFreshness.cached,
      );
      expect(calls, 1);
      clock = clock.add(const Duration(hours: 3));
      expect((await repository.loadElements()).freshness, SpaceFreshness.stale);
      expect(calls, 2);
    });

    test('parses the current CSV/OMM schema for NORAD 25544', () {
      final repository = CachedCelestrakIssRepository(
        ResilientHttpClient(MockClient((_) async => http.Response('', 200))),
        MemoryKeyValueStore(),
      );
      final elements = repository.parseCelestrakCsv(
        _issCsv,
        fetchedAtUtc: referenceInstant,
      );
      expect(elements.noradCatalogId, 25544);
      expect(
        elements.epochUtc,
        DateTime.utc(2026, 12, 27, 15, 16, 57, 428, 256),
      );
      expect(elements.meanMotionRevPerDay, closeTo(15.50019224, 1e-10));
      expect(elements.eccentricity, closeTo(0.00065181, 1e-10));
      expect(
        elements.validUntilUtc,
        referenceInstant.add(const Duration(hours: 2)),
      );
    });

    test('rejects wrong catalog and incomplete OMM rows', () {
      final repository = CachedCelestrakIssRepository(
        ResilientHttpClient(MockClient((_) async => http.Response('', 200))),
        MemoryKeyValueStore(),
      );
      expect(
        () => repository.parseCelestrakCsv(
          _issCsv.replaceFirst(',25544,', ',12345,'),
          fetchedAtUtc: referenceInstant,
        ),
        throwsA(isA<SpaceDataException>()),
      );
      expect(
        () => repository.parseCelestrakCsv(
          'OBJECT_NAME,NORAD_CAT_ID\nISS,25544,extra',
          fetchedAtUtc: referenceInstant,
        ),
        throwsA(isA<SpaceDataException>()),
      );
    });

    test('matches an independent Skyfield/python-sgp4 TEME fixture', () {
      final elements = _referenceElements(referenceInstant);
      final snapshot = const IssPropagationService().calculate(
        elements: elements,
        atUtc: referenceInstant,
        observer: _referenceObserver,
      );

      // Frozen with Skyfield 1.54 + python-sgp4 2.25 from the same OMM.
      expect(snapshot.temePositionKilometers.x, closeTo(-5034.786702, 0.03));
      expect(snapshot.temePositionKilometers.y, closeTo(-3019.248117, 0.03));
      expect(snapshot.temePositionKilometers.z, closeTo(3406.465059, 0.03));
      expect(
        snapshot.temeVelocityKilometersPerSecond.x,
        closeTo(0.527954, 0.00003),
      );
      expect(
        snapshot.temeVelocityKilometersPerSecond.y,
        closeTo(-6.099590, 0.00003),
      );
      expect(
        snapshot.temeVelocityKilometersPerSecond.z,
        closeTo(-4.617373, 0.00003),
      );
      expect(snapshot.position.latitudeDegrees, closeTo(30.281536, 0.02));
      expect(snapshot.position.longitudeDegrees, closeTo(-66.022589, 0.02));
      expect(snapshot.position.altitudeKilometers, closeTo(414.67856, 0.1));
      expect(snapshot.track, hasLength(69));
    });

    test('pass times agree with Skyfield and visibility stays distinct', () {
      final snapshot = const IssPropagationService().calculate(
        elements: _referenceElements(referenceInstant),
        atUtc: referenceInstant,
        observer: _referenceObserver,
      );
      final first = snapshot.passes.first;
      final skyfieldRise = DateTime.parse('2026-12-28T13:27:14.970Z');
      final skyfieldPeak = DateTime.parse('2026-12-28T13:32:00.994Z');
      final skyfieldSet = DateTime.parse('2026-12-28T13:36:45.110Z');
      expect(
        first.riseUtc.difference(skyfieldRise).abs(),
        lessThan(const Duration(seconds: 8)),
      );
      expect(
        first.culminationUtc.difference(skyfieldPeak).abs(),
        lessThan(const Duration(seconds: 8)),
      );
      expect(
        first.setUtc.difference(skyfieldSet).abs(),
        lessThan(const Duration(seconds: 8)),
      );
      expect(first.maximumElevationDegrees, closeTo(14.9872, 0.3));
      // Skyfield gives Sun altitude +0.91 degrees: geometric pass, not dark-sky visibility.
      expect(first.potentiallyVisible, isFalse);
    });

    test('refuses propagation after the documented element-age gate', () {
      expect(
        () => const IssPropagationService().calculate(
          elements: _referenceElements(referenceInstant),
          atUtc: DateTime.utc(2026, 12, 31, 16),
        ),
        throwsA(
          isA<SpaceDataException>().having(
            (error) => error.kind,
            'kind',
            SpaceFailureKind.staleElements,
          ),
        ),
      );
    });
  });

  group('JPL CAD', () {
    test('validates version, interval and nullable physical fields', () async {
      final repository = CachedJplNeoRepository(
        ResilientHttpClient(MockClient((_) async => http.Response('', 200))),
        MemoryKeyValueStore(),
      );
      final catalog = repository.parseResponse(
        jsonEncode(_jplPayload),
        fetchedAtUtc: referenceInstant,
      );
      expect(catalog.apiVersion, '1.5');
      final item = catalog.approaches.single;
      expect(item.closeApproachTdb, '2026-Dec-31 04:05');
      expect(item.minimumDistanceAu, 0.009);
      expect(item.distanceAu, 0.01);
      expect(item.maximumDistanceAu, 0.011);
      expect(item.diameterKilometers, isNull);
      expect(item.distanceKilometers, closeTo(1495978.707, 0.001));
      expect(item.lunarDistances, closeTo(3.891724, 0.00001));
    });

    test('rejects schema version drift and incoherent uncertainty', () {
      final repository = CachedJplNeoRepository(
        ResilientHttpClient(MockClient((_) async => http.Response('', 200))),
        MemoryKeyValueStore(),
      );
      final wrongVersion = Map<String, Object?>.from(_jplPayload)
        ..['signature'] = {'version': '2.0', 'source': 'NASA/JPL CAD'};
      expect(
        () => repository.parseResponse(
          jsonEncode(wrongVersion),
          fetchedAtUtc: referenceInstant,
        ),
        throwsA(
          isA<SpaceDataException>().having(
            (e) => e.kind,
            'kind',
            SpaceFailureKind.unsupportedSchema,
          ),
        ),
      );
      final wrongInterval =
          jsonDecode(jsonEncode(_jplPayload)) as Map<String, Object?>;
      ((wrongInterval['data']! as List<Object?>).first as List<Object?>)[5] =
          '0.012';
      expect(
        () => repository.parseResponse(
          jsonEncode(wrongInterval),
          fetchedAtUtc: referenceInstant,
        ),
        throwsA(isA<SpaceDataException>()),
      );
    });

    test(
      'deduplicates simultaneous requests and serves its fresh cache',
      () async {
        var calls = 0;
        final completer = Completer<http.Response>();
        final repository = CachedJplNeoRepository(
          ResilientHttpClient(
            MockClient((_) {
              calls += 1;
              return completer.future;
            }),
          ),
          MemoryKeyValueStore(),
          now: () => referenceInstant,
        );
        final first = repository.load();
        final second = repository.load();
        completer.complete(http.Response(jsonEncode(_jplPayload), 200));
        expect((await first).freshness, SpaceFreshness.live);
        expect((await second).freshness, SpaceFreshness.live);
        expect((await repository.load()).freshness, SpaceFreshness.cached);
        expect(calls, 1);
      },
    );
  });
}

const _referenceObserver = ObserverLocation(
  id: 'montemorelos-test',
  label: 'Montemorelos (fixture)',
  latitudeDegrees: 25.1892,
  longitudeDegrees: -99.8281,
  elevationMeters: 432,
  ianaTimeZone: 'America/Monterrey',
);

const _apodImage = <String, Object?>{
  'date': '2026-12-28',
  'post_id': 123,
  'title': 'A &amp; B',
  'permalink': 'https://science.nasa.gov/universe/apod/test/',
  'media_type': 'image',
  'explanation': '<p>Original English explanation.</p>',
  'hdurl': 'https://apod.nasa.gov/image.jpg',
  'credit': 'NASA / Fixture',
  'copyright': 'Third-party author',
  'alt': 'Fixture image',
};

const _issCsv =
    'OBJECT_NAME,OBJECT_ID,EPOCH,MEAN_MOTION,ECCENTRICITY,INCLINATION,RA_OF_ASC_NODE,ARG_OF_PERICENTER,MEAN_ANOMALY,EPHEMERIS_TYPE,CLASSIFICATION_TYPE,NORAD_CAT_ID,ELEMENT_SET_NO,REV_AT_EPOCH,BSTAR,MEAN_MOTION_DOT,MEAN_MOTION_DDOT\r\n'
    'ISS (ZARYA),1998-067A,2026-12-27T15:16:57.428256,15.50019224,.00065181,51.6323,62.5970,173.8499,186.2571,0,U,25544,999,60174,.99677441E-4,.5241E-4,0';

IssElements _referenceElements(DateTime fetchedAt) => IssElements(
  objectName: 'ISS (ZARYA)',
  objectId: '1998-067A',
  noradCatalogId: 25544,
  epochUtc: DateTime.parse('2026-12-27T15:16:57.428256Z'),
  meanMotionRevPerDay: 15.50019224,
  eccentricity: 0.00065181,
  inclinationDegrees: 51.6323,
  raanDegrees: 62.5970,
  argumentOfPericenterDegrees: 173.8499,
  meanAnomalyDegrees: 186.2571,
  bStar: 0.000099677441,
  meanMotionDotRevPerDay2: 0.00005241,
  meanMotionDdotRevPerDay3: 0,
  fetchedAtUtc: fetchedAt,
  validUntilUtc: fetchedAt.add(const Duration(hours: 2)),
);

const _jplPayload = <String, Object?>{
  'signature': {
    'version': '1.5',
    'source': 'NASA/JPL SBDB Close Approach Data API',
  },
  'count': 1,
  'fields': [
    'des',
    'orbit_id',
    'jd',
    'cd',
    'dist',
    'dist_min',
    'dist_max',
    'v_rel',
    't_sigma_f',
    'h',
    'diameter',
    'diameter_sigma',
    'fullname',
  ],
  'data': [
    [
      '2026 AB',
      '12',
      '2461405.67014',
      '2026-Dec-31 04:05',
      '0.010',
      '0.009',
      '0.011',
      '12.3',
      '00:02',
      '24.1',
      null,
      null,
      '(2026 AB)',
    ],
  ],
};
