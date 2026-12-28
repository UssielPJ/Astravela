import 'dart:convert';

import 'package:astravela/core/storage/key_value_store.dart';
import 'package:astravela/features/maps/data/map_repository.dart';
import 'package:astravela/features/maps/data/saved_place_store.dart';
import 'package:astravela/features/maps/domain/map_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundled regional layer preserves source metadata and exact fixture',
    () async {
      final dataset = await const AssetMapDatasetRepository().load();
      expect(dataset.lightGrid.year, 2024);
      expect(dataset.lightGrid.unit, 'nW/cm2/sr');
      expect(dataset.lightGrid.sourceResolutionArcSeconds, 15);
      expect(dataset.lightGrid.analysisCellDegrees, 1);
      expect(dataset.lightGrid.cells, hasLength(300));
      expect(dataset.countries, isNotEmpty);

      final fixture = dataset.lightGrid.cellAt(const MapPoint(24.5, -100.5));
      expect(fixture, isNotNull);
      expect(fixture!.meanRadiance, closeTo(0.09100417749130461, 1e-15));
      expect(fixture.valuedCells, 57600);
    },
  );

  test('missing coverage stays unknown rather than becoming zero', () async {
    final dataset = await const AssetMapDatasetRepository().load();
    expect(dataset.lightGrid.cellAt(const MapPoint(40, -100)), isNull);
  });

  test(
    'radiance legend is deterministic and does not claim Bortle classes',
    () {
      expect(classifyRadiance(0), LightLevel.veryLow);
      expect(classifyRadiance(0.15), LightLevel.low);
      expect(classifyRadiance(0.5), LightLevel.moderate);
      expect(classifyRadiance(2), LightLevel.high);
      expect(classifyRadiance(8), LightLevel.veryHigh);
    },
  );

  test('great-circle comparison is symmetric and stable', () {
    const monterrey = MapPoint(25.6866, -100.3161);
    const mexicoCity = MapPoint(19.4326, -99.1332);
    expect(
      monterrey.distanceKilometersTo(mexicoCity),
      closeTo(mexicoCity.distanceKilometersTo(monterrey), 1e-9),
    );
    expect(monterrey.distanceKilometersTo(mexicoCity), closeTo(704, 4));
  });

  test('WGS84 Web Mercator projection round-trips and clamps polar input', () {
    const point = MapPoint(25.6866, -100.3161);
    final projected = WebMercator.project(point);
    final restored = WebMercator.unproject(projected);
    expect(restored.latitude, closeTo(point.latitude, 1e-10));
    expect(restored.longitude, closeTo(point.longitude, 1e-10));
    expect(
      WebMercator.unproject(WebMercator.project(const MapPoint(90, 0)))
          .latitude,
      closeTo(WebMercator.maxLatitude, 1e-10),
    );
  });

  test(
    'saved places persist locally and delete without losing other entries',
    () async {
      final memory = MemoryKeyValueStore();
      final store = SavedPlaceStore(memory);
      final first = SavedObservationPlace(
        id: 'one',
        name: 'Sierra',
        point: const MapPoint(24, -101),
        createdAtUtc: DateTime.utc(2026),
        note: 'Acceso por verificar',
      );
      final second = SavedObservationPlace(
        id: 'two',
        name: 'Desierto',
        point: const MapPoint(28, -104),
        createdAtUtc: DateTime.utc(2026, 2),
      );
      await store.save(first);
      await store.save(second);
      expect((await store.load()).map((place) => place.id), ['two', 'one']);
      expect((await store.remove('two')).single.name, 'Sierra');
    },
  );

  test('corrupt saved data fails closed to an empty list', () async {
    final memory = MemoryKeyValueStore({
      'maps.saved_places.v1': 'private-corrupt',
    });
    expect(await SavedPlaceStore(memory).load(), isEmpty);
    expect(await memory.readString('maps.saved_places.v1'), isNull);
  });

  test(
    'malformed light layer is rejected instead of displaying fake values',
    () async {
      final bundle = _MemoryAssetBundle({
        'assets/maps/eog_vnl_2024_mexico_1deg.json': jsonEncode({
          'year': 2024,
          'unit': 'nW/cm2/sr',
          'source_resolution_arc_seconds': 15,
          'analysis_cell_degrees': 1,
          'notice': 'fixture',
          'cells': [
            {'west': -101, 'south': 24, 'mean_radiance': 'not-a-number'},
          ],
        }),
        'assets/maps/natural_earth_countries_110m_region.geojson':
            '{"features":[]}',
      });
      expect(
        AssetMapDatasetRepository(bundle).load(),
        throwsA(isA<TypeError>()),
      );
    },
  );
}

class _MemoryAssetBundle extends CachingAssetBundle {
  _MemoryAssetBundle(this.values);

  final Map<String, String> values;

  @override
  Future<ByteData> load(String key) {
    final value = values[key];
    if (value == null) throw StateError('Missing $key');
    final bytes = utf8.encode(value);
    return Future.value(ByteData.sublistView(Uint8List.fromList(bytes)));
  }
}
