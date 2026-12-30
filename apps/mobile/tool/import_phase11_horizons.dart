// Explicit developer-only fixture retrieval. No runtime or per-observer calls.
// Sequential requests follow JPL's one-request-at-a-time fair-use rule.
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final cases = <Map<String, Object>>[
    {
      'id': 'venus-jupiter-2025',
      'start': '2025-08-11',
      'end': '2025-08-14',
      'bodies': {'venus': '299', 'jupiter': '599'},
      'kinds': ['longitudeConjunction', 'closestApproach'],
    },
    {
      'id': 'moon-jupiter-2025',
      'start': '2025-01-09',
      'end': '2025-01-12',
      'bodies': {'moon': '301', 'jupiter': '599'},
      'kinds': ['longitudeConjunction', 'closestApproach'],
    },
    {
      'id': 'mars-opposition-2025',
      'start': '2025-01-15',
      'end': '2025-01-18',
      'bodies': {'sun': '10', 'mars': '499'},
      'kinds': ['longitudeOpposition'],
    },
    {
      'id': 'jupiter-opposition-2026',
      'start': '2026-01-09',
      'end': '2026-01-12',
      'bodies': {'sun': '10', 'jupiter': '599'},
      'kinds': ['longitudeOpposition'],
    },
    {
      'id': 'venus-elongation-2025',
      'start': '2025-01-08',
      'end': '2025-01-12',
      'bodies': {'sun': '10', 'venus': '299'},
      'kinds': ['greatestElongation'],
    },
    {
      'id': 'mercury-elongation-2025',
      'start': '2025-03-06',
      'end': '2025-03-10',
      'bodies': {'sun': '10', 'mercury': '199'},
      'kinds': ['greatestElongation'],
    },
  ];
  final client = http.Client();
  final output = <Map<String, Object>>[];
  try {
    for (final item in cases) {
      final tables = <String, Object>{};
      for (final body in (item['bodies'] as Map<String, String>).entries) {
        final query = <String, String>{
          'format': 'json',
          'COMMAND': "'${body.value}'",
          'EPHEM_TYPE': "'OBSERVER'",
          'CENTER': "'500@399'",
          'START_TIME': "'${item['start']}'",
          'STOP_TIME': "'${item['end']}'",
          'STEP_SIZE': "'10 m'",
          'QUANTITIES': "'2,31'",
          'ANG_FORMAT': "'DEG'",
          'CSV_FORMAT': "'YES'",
          'EXTRA_PREC': "'YES'",
          'APPARENT': "'AIRLESS'",
          'TIME_TYPE': "'UT'",
        };
        final url = Uri.https('ssd.jpl.nasa.gov', '/api/horizons.api', query);
        final response = await client
            .get(
              url,
              headers: {
                'User-Agent': 'Astravela-Scientific-Validation/phase11',
              },
            )
            .timeout(const Duration(seconds: 45));
        if (response.statusCode != 200) {
          throw HttpException('JPL ${response.statusCode}');
        }
        final payload = jsonDecode(response.body) as Map<String, dynamic>;
        final result = payload['result'] as String?;
        if (result == null ||
            !result.contains(r'$$SOE') ||
            !result.contains('GEOCENTRIC') ||
            !result.contains('ObsEcLon')) {
          throw const FormatException('Missing geocentric Horizons table');
        }
        final data = result.split(r'$$SOE')[1].split(r'$$EOE')[0];
        final rows = <List<Object>>[];
        for (final line in const LineSplitter().convert(data)) {
          if (line.trim().isEmpty) continue;
          final cells = line.split(',').map((s) => s.trim()).toList();
          final at = _parseUtc(cells[0]);
          rows.add([
            at.toIso8601String(),
            ...cells.skip(3).take(4).map(double.parse),
          ]);
        }
        if (rows.length < 100) {
          throw const FormatException('Incomplete reference interval');
        }
        tables[body.key] = {
          'query': query,
          'url': url.toString(),
          'signature': payload['signature'],
          'header': result.split(r'$$SOE')[0].split('Ephemeris /').last,
          'columns': [
            'utc',
            'raDegrees',
            'decDegrees',
            'eclipticLonDegrees',
            'eclipticLatDegrees',
          ],
          'rows': rows,
        };
        stdout.writeln('${item['id']} ${body.key}: ${rows.length} rows');
      }
      output.add({...item, 'tables': tables});
    }
    final fixture = File('test/fixtures/phase11_horizons.json');
    await fixture.parent.create(recursive: true);
    await fixture.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert({'source': 'NASA/JPL Horizons API', 'retrievedAtUtc': DateTime.now().toUtc().toIso8601String(), 'timeScale': 'UTC (Horizons UT after 1962)', 'referenceStepMinutes': 10, 'cases': output})}\n',
    );
  } finally {
    client.close();
  }
}

DateTime _parseUtc(String text) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final fields = text.split(RegExp(r'[- :]'));
  if (fields.length != 5 || !months.contains(fields[1])) {
    throw FormatException('Unexpected Horizons UTC format', text);
  }
  return DateTime.utc(
    int.parse(fields[0]),
    months.indexOf(fields[1]) + 1,
    int.parse(fields[2]),
    int.parse(fields[3]),
    int.parse(fields[4]),
  );
}
