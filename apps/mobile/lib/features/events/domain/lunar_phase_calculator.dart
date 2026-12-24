import 'package:astronomia/moonphase.dart' as moon_phase;

import 'astronomical_event.dart';

class PrincipalPhaseInstant {
  const PrincipalPhaseInstant({required this.phase, required this.atUtc});

  final PrincipalLunarPhase phase;
  final DateTime atUtc;
}

class LunarPhaseCalculator {
  const LunarPhaseCalculator();

  static const methodVersion = 'meeus-ch49-principal-phases-v1';

  List<PrincipalPhaseInstant> between(DateTime startUtc, DateTime endUtc) {
    final start = startUtc.toUtc();
    final end = endUtc.toUtc();
    if (!end.isAfter(start)) return const [];

    final byKey = <String, PrincipalPhaseInstant>{};
    var sample = start.subtract(const Duration(days: 20));
    final sampleEnd = end.add(const Duration(days: 20));
    while (!sample.isAfter(sampleEnd)) {
      final year = _decimalYear(sample);
      for (final phase in PrincipalLunarPhase.values) {
        final jde = switch (phase) {
          PrincipalLunarPhase.newMoon => moon_phase.newMoon(year),
          PrincipalLunarPhase.firstQuarter => moon_phase.first(year),
          PrincipalLunarPhase.fullMoon => moon_phase.full(year),
          PrincipalLunarPhase.lastQuarter => moon_phase.last(year),
        };
        final at = _dynamicalJulianDayToUtc(jde);
        if (!at.isBefore(start) && at.isBefore(end)) {
          final key = '${phase.name}:${at.millisecondsSinceEpoch ~/ 60000}';
          byKey[key] = PrincipalPhaseInstant(phase: phase, atUtc: at);
        }
      }
      sample = sample.add(const Duration(days: 5));
    }
    final result = byKey.values.toList()
      ..sort((a, b) => a.atUtc.compareTo(b.atUtc));
    return List.unmodifiable(result);
  }

  double _decimalYear(DateTime utc) {
    final yearStart = DateTime.utc(utc.year);
    final nextYear = DateTime.utc(utc.year + 1);
    return utc.year +
        utc.difference(yearStart).inMilliseconds /
            nextYear.difference(yearStart).inMilliseconds;
  }

  DateTime _dynamicalJulianDayToUtc(double jde) {
    var utc = DateTime.fromMillisecondsSinceEpoch(
      ((jde - 2440587.5) * Duration.millisecondsPerDay).round(),
      isUtc: true,
    );
    for (var i = 0; i < 2; i++) {
      final deltaT = _approximateDeltaTSeconds(utc);
      utc = DateTime.fromMillisecondsSinceEpoch(
        ((jde - 2440587.5 - deltaT / 86400) * Duration.millisecondsPerDay)
            .round(),
        isUtc: true,
      );
    }
    return utc;
  }

  double _approximateDeltaTSeconds(DateTime utc) {
    final year = utc.year + (utc.month - 0.5) / 12;
    final t = year - 2000;
    return 62.92 + 0.32217 * t + 0.005589 * t * t;
  }
}
