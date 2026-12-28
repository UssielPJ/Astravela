import 'dart:convert';
import 'dart:io';

const _naturalEarthUrl =
    'https://raw.githubusercontent.com/nvkelso/natural-earth-vector/'
    'master/geojson/ne_110m_admin_0_countries.geojson';
const _vnlEndpoint = 'https://data-geo.baobabtech.app/v1/vnl/polygon?year=2024';

Future<void> main(List<String> arguments) async {
  final output = Directory(
    arguments.isEmpty ? 'apps/mobile/assets/maps' : arguments.first,
  );
  await output.create(recursive: true);
  final client = HttpClient()..userAgent = 'Astravela map asset importer/1.0';
  try {
    final countries = await _downloadJson(client, Uri.parse(_naturalEarthUrl));
    final features = (countries['features'] as List<Object?>)
        .cast<Map<String, Object?>>();
    final mexico = features.singleWhere(
      (feature) =>
          (feature['properties'] as Map<String, Object?>)['ADM0_A3'] == 'MEX',
    );
    final regional = features
        .where(_intersectsRegionalBounds)
        .map((feature) {
          final properties = feature['properties'] as Map<String, Object?>;
          return <String, Object?>{
            'type': 'Feature',
            'properties': <String, Object?>{
              'name': properties['NAME_ES'] ?? properties['NAME'],
              'iso3': properties['ADM0_A3'],
            },
            'geometry': feature['geometry'],
          };
        })
        .toList(growable: false);
    await _writeJson(
      File('${output.path}/natural_earth_countries_110m_region.geojson'),
      <String, Object?>{
        'type': 'FeatureCollection',
        'source': _naturalEarthUrl,
        'license': 'Public domain',
        'features': regional,
      },
    );

    final selectedCells = <({int lon, int lat})>{};
    for (var lat = 13; lat < 34; lat++) {
      for (var lon = -119; lon < -85; lon++) {
        if (_contains(
          mexico['geometry'] as Map<String, Object?>,
          lon + .5,
          lat + .5,
        )) {
          for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
              final cell = (lon: lon + dx, lat: lat + dy);
              if (cell.lon >= -120 &&
                  cell.lon < -85 &&
                  cell.lat >= 12 &&
                  cell.lat < 35) {
                selectedCells.add(cell);
              }
            }
          }
        }
      }
    }
    final ordered = selectedCells.toList()
      ..sort(
        (a, b) =>
            a.lat == b.lat ? a.lon.compareTo(b.lon) : a.lat.compareTo(b.lat),
      );
    stdout.writeln('Fetching ${ordered.length} regional 1 degree cells...');
    final cells = <Map<String, Object?>>[];
    for (var index = 0; index < ordered.length; index++) {
      final cell = ordered[index];
      final result = await _queryCell(client, cell.lon, cell.lat);
      cells.add(<String, Object?>{
        'west': cell.lon,
        'south': cell.lat,
        'mean_radiance': result['mean_radiance'],
        'lit_share': result['lit_share'],
        'valued_cells': result['cells'],
      });
      if ((index + 1) % 20 == 0 || index + 1 == ordered.length) {
        stdout.writeln('${index + 1}/${ordered.length}');
      }
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
    await _writeJson(File('${output.path}/eog_vnl_2024_mexico_1deg.json'), {
      'schema_version': 1,
      'dataset': 'VIIRS Nighttime Lights annual VNL V2.2 average_masked',
      'year': 2024,
      'unit': 'nW/cm2/sr',
      'source_resolution_arc_seconds': 15,
      'analysis_cell_degrees': 1,
      'coverage': 'Mexico and one-cell contextual margin',
      'aggregation': 'Area-weighted mean of valued 15 arc-second cell centres inside each 1 degree square',
      'notice': 'This product was made utilizing VIIRS Nighttime Lights (VNL V2.2) data produced by the Earth Observation Group, Payne Institute for Public Policy, Colorado School of Mines.',
      'source': 'Earth Observation Group, Payne Institute for Public Policy, Colorado School of Mines',
      'license': 'CC BY 4.0',
      'distribution': 'https://data-geo.baobabtech.app/vnl',
      'api': _vnlEndpoint,
      'cells': cells,
    });
  } finally {
    client.close(force: true);
  }
}

Future<Map<String, Object?>> _queryCell(
  HttpClient client,
  int west,
  int south,
) async {
  for (var attempt = 0; attempt < 6; attempt++) {
    try {
      final request = await client.postUrl(Uri.parse(_vnlEndpoint));
      request.headers.contentType = ContentType(
        'application',
        'geo+json',
        charset: 'utf-8',
      );
      request.write(
        jsonEncode({
          'type': 'Polygon',
          'coordinates': [
            [
              [west, south],
              [west + 1, south],
              [west + 1, south + 1],
              [west, south + 1],
              [west, south],
            ],
          ],
        }),
      );
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode == 429) {
        final retry =
            int.tryParse(response.headers.value('retry-after') ?? '') ?? 15;
        await Future<void>.delayed(Duration(seconds: retry));
        continue;
      }
      if (response.statusCode != 200) {
        throw HttpException('VNL API ${response.statusCode}: $body');
      }
      return (jsonDecode(body) as Map<Object?, Object?>)
          .cast<String, Object?>();
    } on HttpException {
      if (attempt == 5) rethrow;
      await Future<void>.delayed(Duration(seconds: 2 << attempt));
    } on SocketException {
      if (attempt == 5) rethrow;
      await Future<void>.delayed(Duration(seconds: 2 << attempt));
    }
  }
  throw StateError('Unreachable retry state.');
}

Future<Map<String, Object?>> _downloadJson(HttpClient client, Uri uri) async {
  final response = await (await client.getUrl(uri)).close();
  if (response.statusCode != 200) {
    throw HttpException('Download failed: ${response.statusCode}', uri: uri);
  }
  return (jsonDecode(
    await utf8.decoder.bind(response).join(),
  ) as Map<Object?, Object?>).cast<String, Object?>();
}

Future<void> _writeJson(File file, Object value) => file.writeAsString(
  '${const JsonEncoder.withIndent('  ').convert(value)}\n',
);

bool _intersectsRegionalBounds(Map<String, Object?> feature) {
  var found = false;
  void walk(Object? value) {
    if (found || value is! List<Object?>) return;
    if (value.length >= 2 && value[0] is num && value[1] is num) {
      final lon = (value[0] as num).toDouble();
      final lat = (value[1] as num).toDouble();
      found = lon >= -130 && lon <= -75 && lat >= 5 && lat <= 40;
      return;
    }
    for (final child in value) {
      walk(child);
    }
  }

  walk((feature['geometry'] as Map<String, Object?>)['coordinates']);
  return found;
}

bool _contains(Map<String, Object?> geometry, double x, double y) {
  final type = geometry['type'];
  final coordinates = geometry['coordinates'] as List<Object?>;
  final polygons = type == 'Polygon' ? <Object?>[coordinates] : coordinates;
  for (final polygonValue in polygons) {
    final rings = polygonValue as List<Object?>;
    if (rings.isEmpty || !_insideRing(rings.first as List<Object?>, x, y))
      continue;
    if (rings.skip(1).any((ring) => _insideRing(ring as List<Object?>, x, y))) {
      continue;
    }
    return true;
  }
  return false;
}

bool _insideRing(List<Object?> ring, double x, double y) {
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final a = ring[i] as List<Object?>;
    final b = ring[j] as List<Object?>;
    final ax = (a[0] as num).toDouble();
    final ay = (a[1] as num).toDouble();
    final bx = (b[0] as num).toDouble();
    final by = (b[1] as num).toDouble();
    if ((ay > y) != (by > y) && x < (bx - ax) * (y - ay) / (by - ay) + ax) {
      inside = !inside;
    }
  }
  return inside;
}
