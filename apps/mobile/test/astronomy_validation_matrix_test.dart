import 'dart:math' as math;

import 'package:astravela/features/astronomy/data/meeus_astronomy_engine.dart';
import 'package:astravela/features/astronomy/domain/astronomy_engine.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = MeeusAstronomyEngine();

  test('nine-body topocentric positions match frozen Horizons matrix', () async {
    final equatorialErrors = <double>[];
    final horizontalErrors = <double>[];
    final elevationErrors = <double>[];
    final distanceRelativeErrors = <double>[];
    for (final fixture in _fixtures) {
      final actual = await engine.position(
        body: fixture.body,
        atUtc: fixture.atUtc,
        observer: _sites[fixture.site]!,
      );
      final equatorialError = _sphericalSeparation(
        actual.equatorial.rightAscensionDegrees,
        actual.equatorial.declinationDegrees,
        fixture.ra,
        fixture.dec,
      );
      final horizontalError = _sphericalSeparation(
        actual.horizontal.azimuthDegreesTrueNorth,
        actual.horizontal.elevationDegrees,
        fixture.azimuth,
        fixture.elevation,
      );
      final elevationError =
          (actual.horizontal.elevationDegrees - fixture.elevation).abs();
      final distanceError =
          (actual.distanceAstronomicalUnits - fixture.distanceAu).abs() /
          fixture.distanceAu;
      equatorialErrors.add(equatorialError);
      horizontalErrors.add(horizontalError);
      elevationErrors.add(elevationError);
      distanceRelativeErrors.add(distanceError);

      expect(
        equatorialError,
        lessThan(0.12),
        reason: '${fixture.site}/${fixture.body.name} equatorial',
      );
      expect(
        horizontalError,
        lessThan(0.12),
        reason: '${fixture.site}/${fixture.body.name} horizontal',
      );
      expect(
        elevationError,
        lessThan(0.10),
        reason: '${fixture.site}/${fixture.body.name} elevation',
      );
      expect(
        distanceError,
        lessThan(0.002),
        reason: '${fixture.site}/${fixture.body.name} distance',
      );
    }
    // ignore: avoid_print
    print(
      'Horizons matrix n=${_fixtures.length}: '
      'eq max=${_max(equatorialErrors).toStringAsFixed(5)}° '
      'mean=${_mean(equatorialErrors).toStringAsFixed(5)}°; '
      'horizontal max=${_max(horizontalErrors).toStringAsFixed(5)}° '
      'mean=${_mean(horizontalErrors).toStringAsFixed(5)}°; '
      'elevation max=${_max(elevationErrors).toStringAsFixed(5)}°; '
      'distance max=${(_max(distanceRelativeErrors) * 100).toStringAsFixed(5)}%',
    );
  });

  test('circular separation handles the 359 to 0 degree crossing', () {
    expect(_sphericalSeparation(359.9, 0, 0.1, 0), closeTo(0.2, 1e-9));
  });
}

double _sphericalSeparation(
  double lon1,
  double lat1,
  double lon2,
  double lat2,
) {
  final lambda1 = lon1 * math.pi / 180;
  final lambda2 = lon2 * math.pi / 180;
  final phi1 = lat1 * math.pi / 180;
  final phi2 = lat2 * math.pi / 180;
  final cosine =
      math.sin(phi1) * math.sin(phi2) +
      math.cos(phi1) * math.cos(phi2) * math.cos(lambda1 - lambda2);
  return math.acos(cosine.clamp(-1, 1)) * 180 / math.pi;
}

double _max(List<double> values) => values.reduce(math.max);
double _mean(List<double> values) =>
    values.reduce((left, right) => left + right) / values.length;

class _Fixture {
  const _Fixture(
    this.site,
    this.body,
    this.ra,
    this.dec,
    this.azimuth,
    this.elevation,
    this.distanceAu,
  );

  final String site;
  final SolarSystemBody body;
  final double ra;
  final double dec;
  final double azimuth;
  final double elevation;
  final double distanceAu;

  DateTime get atUtc => _instants[site]!;
}

const _sites = <String, ObserverLocation>{
  'mexico': ObserverLocation(
    id: 'mexico',
    label: 'Montemorelos',
    latitudeDegrees: 25.1892,
    longitudeDegrees: -99.8281,
    elevationMeters: 430,
    ianaTimeZone: 'America/Monterrey',
  ),
  'ecuador': ObserverLocation(
    id: 'ecuador',
    label: 'Quito',
    latitudeDegrees: -0.1807,
    longitudeDegrees: -78.4678,
    elevationMeters: 2850,
    ianaTimeZone: 'America/Guayaquil',
  ),
  'sydney': ObserverLocation(
    id: 'sydney',
    label: 'Sydney',
    latitudeDegrees: -33.8688,
    longitudeDegrees: 151.2093,
    elevationMeters: 58,
    ianaTimeZone: 'Australia/Sydney',
  ),
  'new_york': ObserverLocation(
    id: 'new_york',
    label: 'New York',
    latitudeDegrees: 40.7128,
    longitudeDegrees: -74.006,
    elevationMeters: 10,
    ianaTimeZone: 'America/New_York',
  ),
  'tromso': ObserverLocation(
    id: 'tromso',
    label: 'Tromsø',
    latitudeDegrees: 69.6492,
    longitudeDegrees: 18.9553,
    elevationMeters: 10,
    ianaTimeZone: 'Europe/Oslo',
  ),
};

final _instants = <String, DateTime>{
  'mexico': DateTime.parse('2025-01-15T06:00:00Z'),
  'ecuador': DateTime.parse('2025-03-20T12:00:00Z'),
  'sydney': DateTime.parse('2025-06-21T06:00:00Z'),
  'new_york': DateTime.parse('2025-09-22T22:00:00Z'),
  'tromso': DateTime.parse('2025-12-21T12:00:00Z'),
};

const _fixtures = <_Fixture>[
  _Fixture(
    'mexico',
    SolarSystemBody.sun,
    297.293635472,
    -21.070150162,
    287.721627819,
    -78.075485375,
    0.98367659208295,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.moon,
    135.465285268,
    20.850085651,
    92.565850562,
    61.794397611,
    0.00254823938373,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.mercury,
    280.884811476,
    -23.783656788,
    70.839506270,
    -85.899974585,
    1.33194288016367,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.venus,
    343.846462047,
    -7.059639703,
    277.258437307,
    -31.229766134,
    0.64538732446321,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.mars,
    119.475961322,
    25.038795380,
    87.599148439,
    77.004096849,
    0.64303534373150,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.jupiter,
    70.541398084,
    21.676161036,
    270.932299023,
    58.167452379,
    4.32725152867827,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.saturn,
    347.625202649,
    -7.423363987,
    275.061630325,
    -27.983514664,
    10.2229882766212,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.uranus,
    51.041405391,
    18.373786450,
    273.593308937,
    39.643743640,
    19.0694272156136,
  ),
  _Fixture(
    'mexico',
    SolarSystemBody.neptune,
    358.258409366,
    -2.147064333,
    275.343193758,
    -16.152768669,
    30.3397371094672,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.sun,
    0.115502124,
    0.048807230,
    89.919631856,
    9.689696343,
    0.99591722219084,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.moon,
    244.586171457,
    -26.872773209,
    228.840290878,
    46.899194312,
    0.00265430029108,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.mercury,
    5.777590630,
    6.341234975,
    83.630655921,
    3.983105881,
    0.64671642670728,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.venus,
    0.482470179,
    9.517056177,
    80.329142773,
    9.163188312,
    0.28128627396933,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.mars,
    112.422735129,
    24.843228412,
    334.593755739,
    -62.482142434,
    1.03178026947071,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.jupiter,
    73.046418277,
    22.183113284,
    48.032767434,
    -55.894203504,
    5.28936211221032,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.saturn,
    354.417758043,
    -4.507676363,
    94.625115687,
    15.353527865,
    10.5936576018789,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.uranus,
    51.956915863,
    18.618523126,
    65.697670662,
    -39.566666728,
    20.1066838173480,
  ),
  _Fixture(
    'ecuador',
    SolarSystemBody.neptune,
    0.155669410,
    -1.308628596,
    91.296688659,
    9.651334112,
    30.8878589139294,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.sun,
    90.140995088,
    23.439912373,
    305.924286643,
    8.651395421,
    1.01620747661051,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.moon,
    28.408683171,
    15.805676387,
    265.638452426,
    -35.518873296,
    0.00246816544253,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.mercury,
    114.146559755,
    23.394327976,
    323.399149123,
    22.910011392,
    1.05127760788335,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.venus,
    43.831211588,
    13.906942449,
    272.515547888,
    -21.748635907,
    0.86053522045113,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.mars,
    154.595123605,
    11.769180964,
    5.048955252,
    44.226869644,
    1.85469260511365,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.jupiter,
    92.819411519,
    23.268401719,
    307.515980760,
    10.552201054,
    6.15664911557057,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.saturn,
    2.278195543,
    -1.401585626,
    226.383018918,
    -44.031238014,
    9.54900942964110,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.uranus,
    57.056461446,
    19.778067534,
    284.670231903,
    -13.943954818,
    20.3889075679878,
  ),
  _Fixture(
    'sydney',
    SolarSystemBody.neptune,
    2.472053571,
    -0.361892915,
    227.481237076,
    -44.740180995,
    29.9078269825140,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.sun,
    180.135782759,
    -0.061295106,
    261.975302155,
    9.121863983,
    1.00357660640736,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.moon,
    189.921588728,
    -7.506000950,
    249.694360455,
    11.258937126,
    0.00266683734262,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.mercury,
    187.542089274,
    -2.376657163,
    255.169398482,
    13.071433503,
    1.39719315063339,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.venus,
    156.418341626,
    10.970979209,
    285.842936802,
    -1.454223692,
    1.46968703465118,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.mars,
    208.290028448,
    -11.603584131,
    232.881316954,
    20.417230645,
    2.33540863006275,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.jupiter,
    113.132173172,
    21.741486687,
    325.457224273,
    -19.527451569,
    5.45392214104729,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.saturn,
    359.512488647,
    -2.948102926,
    84.691974690,
    -10.632487361,
    8.54716352668584,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.uranus,
    59.269374724,
    20.223413098,
    19.707053336,
    -26.620389921,
    19.0042759419473,
  ),
  _Fixture(
    'new_york',
    SolarSystemBody.neptune,
    1.257324649,
    -0.952409887,
    81.995494686,
    -10.633468900,
    28.8841394533403,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.sun,
    269.858539152,
    -23.440635423,
    197.800057089,
    -4.130948732,
    0.98381282653272,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.moon,
    287.605410456,
    -27.540634661,
    181.486471011,
    -7.197337665,
    0.00268107591235,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.mercury,
    251.669947972,
    -21.662299391,
    214.704862755,
    -5.164581251,
    1.26554353402746,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.venus,
    265.628478237,
    -23.475397512,
    201.655392435,
    -4.661915919,
    1.70489415447911,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.mars,
    275.129701687,
    -24.177232755,
    192.914695251,
    -4.378526468,
    2.41783003180501,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.jupiter,
    114.505090421,
    21.743217671,
    355.135477415,
    1.469682572,
    4.28704471568207,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.saturn,
    356.913941737,
    -3.837493200,
    112.332846911,
    3.969409213,
    9.54366460124671,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.uranus,
    56.071855277,
    19.578786715,
    49.437872984,
    6.770664362,
    18.6473268477779,
  ),
  _Fixture(
    'tromso',
    SolarSystemBody.neptune,
    359.989554772,
    -1.464308349,
    108.642896042,
    5.211118336,
    29.8769159248142,
  ),
];
