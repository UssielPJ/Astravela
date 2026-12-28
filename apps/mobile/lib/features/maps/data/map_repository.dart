import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/map_models.dart';

abstract interface class MapDatasetRepository {
  Future<MapDataset> load();
}

class AssetMapDatasetRepository implements MapDatasetRepository {
  const AssetMapDatasetRepository([this._bundle]);

  final AssetBundle? _bundle;

  AssetBundle get bundle => _bundle ?? rootBundle;

  @override
  Future<MapDataset> load() async {
    final values = await Future.wait([
      bundle.loadString('assets/maps/eog_vnl_2024_mexico_1deg.json'),
      bundle.loadString(
        'assets/maps/natural_earth_countries_110m_region.geojson',
      ),
    ]);
    return MapDataset(
      lightGrid: _parseGrid(jsonDecode(values[0]) as Map<String, Object?>),
      countries: _parseCountries(jsonDecode(values[1]) as Map<String, Object?>),
    );
  }

  LightGrid _parseGrid(Map<String, Object?> json) {
    final size = (json['analysis_cell_degrees'] as num).toDouble();
    return LightGrid(
      year: json['year'] as int,
      unit: json['unit'] as String,
      sourceResolutionArcSeconds: json['source_resolution_arc_seconds'] as int,
      analysisCellDegrees: size,
      notice: json['notice'] as String,
      cells: (json['cells'] as List<Object?>)
          .map((value) {
            final cell = (value as Map<Object?, Object?>)
                .cast<String, Object?>();
            return LightCell(
              west: (cell['west'] as num).toDouble(),
              south: (cell['south'] as num).toDouble(),
              sizeDegrees: size,
              meanRadiance: (cell['mean_radiance'] as num).toDouble(),
              litShare: (cell['lit_share'] as num).toDouble(),
              valuedCells: cell['valued_cells'] as int,
            );
          })
          .toList(growable: false),
    );
  }

  List<CountryShape> _parseCountries(Map<String, Object?> json) {
    final result = <CountryShape>[];
    for (final value in json['features'] as List<Object?>) {
      final feature = (value as Map<Object?, Object?>).cast<String, Object?>();
      final geometry = (feature['geometry'] as Map<Object?, Object?>)
          .cast<String, Object?>();
      final properties = (feature['properties'] as Map<Object?, Object?>)
          .cast<String, Object?>();
      final coordinates = geometry['coordinates'] as List<Object?>;
      final polygons = geometry['type'] == 'Polygon'
          ? <Object?>[coordinates]
          : coordinates;
      for (final polygon in polygons) {
        final rings = (polygon as List<Object?>)
            .map((ring) {
              return (ring as List<Object?>)
                  .map((point) {
                    final pair = point as List<Object?>;
                    return MapPoint(
                      (pair[1] as num).toDouble(),
                      (pair[0] as num).toDouble(),
                    );
                  })
                  .toList(growable: false);
            })
            .toList(growable: false);
        result.add(
          CountryShape(name: properties['name'] as String, rings: rings),
        );
      }
    }
    return result;
  }
}
