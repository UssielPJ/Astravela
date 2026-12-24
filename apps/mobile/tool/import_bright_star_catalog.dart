import 'dart:convert';
import 'dart:io';

const _heasarcEndpoint = 'https://heasarc.gsfc.nasa.gov/xamin/query';
const _iauNames = 'https://www.pas.rochester.edu/~emamajek/WGSN/IAU-CSN.txt';
const _maximumVisualMagnitude = 4.0;

Future<void> main() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    final names = await _loadIauNames(client);
    final uri = Uri.parse(_heasarcEndpoint).replace(
      queryParameters: {
        'table': 'bsc5p',
        'fields': 'hr,name,alt_name,ra,dec,vmag,pmra,pmdec,parallax,spect_type,bv_color',
        'constraint': 'vmag<=$_maximumVisualMagnitude',
        'sortvar': 'vmag',
        'format': 'stream',
        'messages': 'none',
        'resultmax': '1000',
        'ocoordinates': 'J2000',
        'colfilters': 'dec,noround',
      },
    );
    final body = await _get(client, uri);
    final lines = const LineSplitter().convert(body);
    if (lines.isEmpty || !lines.first.startsWith('hr|name|alt_name|')) {
      throw StateError('Unexpected HEASARC stream response.');
    }
    final stars = <Map<String, Object?>>[];
    final seen = <int>{};
    for (final line in lines.skip(1)) {
      if (line.trim().isEmpty) continue;
      final cells = line.split('|');
      if (cells.length != 11) {
        throw FormatException('Expected 11 columns, got ${cells.length}.');
      }
      final hr = int.parse(cells[0]);
      final ra = double.parse(cells[3]);
      final dec = double.parse(cells[4]);
      final magnitude = double.parse(cells[5]);
      if (!seen.add(hr) || ra < 0 || ra >= 360 || dec < -90 || dec > 90) {
        throw StateError('Invalid or duplicate HR $hr.');
      }
      stars.add({
        'id': 'HR $hr',
        'hr': hr,
        'commonName': names[hr],
        'designation': cells[2].trim().isEmpty ? null : cells[2].trim(),
        'raDegJ2000': ra,
        'decDegJ2000': dec,
        'epochJulianYear': 2000.0,
        'visualMagnitude': magnitude,
        'pmRaCosDecArcsecYr': _number(cells[6]),
        'pmDecArcsecYr': _number(cells[7]),
        'parallaxArcsec': _number(cells[8]),
        'spectralType': cells[9].trim().isEmpty ? null : cells[9].trim(),
        'bvColorIndex': _number(cells[10]),
      });
    }
    if (stars.length < 100) {
      throw StateError('Only ${stars.length} stars returned; refusing output.');
    }
    final output = {
      'schemaVersion': 1,
      'catalog': 'Bright Star Catalog, 5th Revised Edition (preliminary)',
      'catalogCode': 'HEASARC BSC5P / V/50',
      'selection': 'visualMagnitude <= $_maximumVisualMagnitude',
      'coordinateFrame': 'ICRS-compatible J2000 catalog coordinates',
      'sourceUrl': 'https://heasarc.gsfc.nasa.gov/W3Browse/catalog/bsc5p.html',
      'queryEndpoint': _heasarcEndpoint,
      'nameSource': 'IAU Catalog of Star Names (mapping when available)',
      'nameSourceUrl': _iauNames,
      'attribution':
          'Hoffleit & Warren (1991); NASA/GSFC HEASARC; IAU WGSN names',
      'objectCount': stars.length,
      'stars': stars,
    };
    final file = File('assets/catalogs/bright_stars_v1.json');
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString('${encoder.convert(output)}\n');
    stdout.writeln('Wrote ${stars.length} stars to ${file.path}.');
  } finally {
    client.close(force: true);
  }
}

double? _number(String value) =>
    value.trim().isEmpty ? null : double.parse(value.trim());

Future<Map<int, String>> _loadIauNames(HttpClient client) async {
  final body = await _get(client, Uri.parse(_iauNames));
  final result = <int, String>{};
  final pattern = RegExp(r'^(\S+)\s+.*?\bHR\s+(\d+)\b');
  for (final line in const LineSplitter().convert(body)) {
    if (line.startsWith('#') || line.startsWith(r'$')) continue;
    final match = pattern.firstMatch(line);
    if (match != null) result[int.parse(match.group(2)!)] = match.group(1)!;
  }
  return result;
}

Future<String> _get(HttpClient client, Uri uri) async {
  final request = await client.getUrl(uri);
  request.headers.set(
    HttpHeaders.userAgentHeader,
    'Astravela catalog importer/1.0',
  );
  final response = await request.close().timeout(const Duration(seconds: 30));
  final body = await utf8.decoder.bind(response).join();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('HTTP ${response.statusCode}: $body', uri: uri);
  }
  return body;
}
