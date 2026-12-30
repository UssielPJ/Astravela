import 'dart:math' as math;

import '../../astronomy/domain/astronomy_engine.dart';
import '../../astronomy/domain/geocentric_ephemeris.dart';

enum PlanetaryPhenomenon {
  longitudeConjunction,
  longitudeOpposition,
  closestApproach,
  greatestElongation,
}

class PlanetaryEventInstant {
  const PlanetaryEventInstant({
    required this.kind,
    required this.first,
    required this.second,
    required this.atUtc,
    required this.separationDegrees,
    required this.signedLongitudeDifferenceDegrees,
    required this.engineVersion,
  });

  final PlanetaryPhenomenon kind;
  final SolarSystemBody first;
  final SolarSystemBody second;
  final DateTime atUtc;
  final double separationDegrees;
  final double signedLongitudeDifferenceDegrees;
  final String engineVersion;

  /// Identity is independent of search bounds, observer and retrieval time.
  /// Revision metadata is separate. The day is the UTC occurrence bucket;
  /// revising an occurrence across midnight requires explicit reconciliation.
  String get id =>
      'planetary:${kind.name}:${first.name}:${second.name}:'
      '${atUtc.toIso8601String().substring(0, 10)}';
}

/// A candidate generator, not an approval of physical accuracy or visibility.
/// All angular roots are in apparent geocentric ecliptic longitude; extrema
/// are of great-circle separation in apparent equatorial coordinates.
class PlanetaryEventSearch {
  PlanetaryEventSearch(this.ephemeris);

  static const methodVersion = 'geocentric-events-v1';
  static const step = Duration(hours: 6);
  static const _stepMs = 6 * Duration.millisecondsPerHour;
  static const _refinementMs = 1000;
  final GeocentricEphemeris ephemeris;
  final _memo = <(SolarSystemBody, int), GeocentricDirection>{};

  List<PlanetaryEventInstant> search({
    required PlanetaryPhenomenon kind,
    required SolarSystemBody first,
    required SolarSystemBody second,
    required DateTime startUtc,
    required DateTime endUtc,
  }) {
    final start = startUtc.toUtc();
    final end = endUtc.toUtc();
    if (!end.isAfter(start) ||
        end.difference(start) > const Duration(days: 366)) {
      throw ArgumentError('Search must be positive and at most 366 days');
    }
    // Scope fixed before reference evaluation. Do not imply ancient/future
    // validation from a modern-date fixture matrix.
    if (start.isBefore(DateTime.utc(2025)) || end.isAfter(DateTime.utc(2028))) {
      throw ArgumentError('Candidate search supports 2025–2027 only');
    }
    if (first == second) throw ArgumentError('Distinct bodies required');
    if (first.index > second.index) {
      final swap = first;
      first = second;
      second = swap;
    }
    if (kind == PlanetaryPhenomenon.longitudeOpposition &&
        (first != SolarSystemBody.sun ||
            second.index < SolarSystemBody.mars.index)) {
      throw ArgumentError('Opposition requires Sun and an exterior planet');
    }
    if (kind == PlanetaryPhenomenon.greatestElongation &&
        (first != SolarSystemBody.sun ||
            (second != SolarSystemBody.mercury &&
                second != SolarSystemBody.venus))) {
      throw ArgumentError('Elongation requires Sun and Mercury or Venus');
    }
    _memo.clear();
    final lower = start.millisecondsSinceEpoch;
    final upper = end.millisecondsSinceEpoch;
    // Absolute grid + margins make extrema at request boundaries detectable
    // and overlapping queries deterministic. Returned interval is [start,end).
    final gridStart = (lower ~/ _stepMs) * _stepMs - _stepMs;
    final gridEnd = ((upper + _stepMs - 1) ~/ _stepMs) * _stepMs + _stepMs;
    final extrema =
        kind == PlanetaryPhenomenon.closestApproach ||
        kind == PlanetaryPhenomenon.greatestElongation;
    double metric(int ms) {
      final a = _direction(first, ms);
      final b = _direction(second, ms);
      if (extrema) {
        final angle = separation(a.equatorial, b.equatorial);
        return kind == PlanetaryPhenomenon.greatestElongation ? -angle : angle;
      }
      final offset = kind == PlanetaryPhenomenon.longitudeOpposition ? 180 : 0;
      return signedAngle(
        b.eclipticLongitudeDegrees - a.eclipticLongitudeDegrees - offset,
      );
    }

    final candidates = <int>[];
    if (extrema) {
      var left = metric(gridStart);
      var middle = metric(gridStart + _stepMs);
      for (var ms = gridStart + 2 * _stepMs; ms <= gridEnd; ms += _stepMs) {
        final right = metric(ms);
        if (middle < left && middle <= right) {
          candidates.add(_minimum(metric, ms - 2 * _stepMs, ms));
        }
        left = middle;
        middle = right;
      }
    } else {
      var previous = metric(gridStart);
      for (var ms = gridStart + _stepMs; ms <= gridEnd; ms += _stepMs) {
        final current = metric(ms);
        if (previous == 0) candidates.add(ms - _stepMs);
        // Opposite signs across ±180 are a branch cut, not a zero crossing.
        if (previous * current < 0 && (current - previous).abs() < 180) {
          candidates.add(_root(metric, ms - _stepMs, ms));
        }
        previous = current;
      }
    }
    final result = <PlanetaryEventInstant>[];
    for (final ms in candidates) {
      final canonicalMs = (ms / 1000).round() * 1000;
      if (canonicalMs < lower || canonicalMs >= upper) continue;
      if (result.isNotEmpty &&
          canonicalMs - result.last.atUtc.millisecondsSinceEpoch < 2000) {
        continue;
      }
      final a = _direction(first, canonicalMs);
      final b = _direction(second, canonicalMs);
      result.add(
        PlanetaryEventInstant(
          kind: kind,
          first: first,
          second: second,
          atUtc: DateTime.fromMillisecondsSinceEpoch(canonicalMs, isUtc: true),
          separationDegrees: separation(a.equatorial, b.equatorial),
          signedLongitudeDifferenceDegrees: signedAngle(
            b.eclipticLongitudeDegrees - a.eclipticLongitudeDegrees,
          ),
          engineVersion: ephemeris.engineVersion,
        ),
      );
    }
    _memo.clear();
    return List.unmodifiable(result);
  }

  GeocentricDirection _direction(SolarSystemBody body, int ms) {
    final key = (body, ms);
    final cached = _memo[key];
    if (cached != null) return cached;
    final value = ephemeris.geocentricDirection(
      body,
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
    );
    if (value.equatorial.isTopocentric ||
        !value.eclipticLongitudeDegrees.isFinite ||
        !value.eclipticLatitudeDegrees.isFinite ||
        !value.equatorial.rightAscensionDegrees.isFinite ||
        !value.equatorial.declinationDegrees.isFinite) {
      throw StateError('Finite geocentric coordinates required');
    }
    if (_memo.length >= 8192) _memo.remove(_memo.keys.first);
    _memo[key] = value;
    return value;
  }

  static double signedAngle(double angle) => (angle + 180) % 360 - 180;

  static double separation(EquatorialCoordinates a, EquatorialCoordinates b) {
    const rad = math.pi / 180;
    final d = (b.declinationDegrees - a.declinationDegrees) * rad / 2;
    final r =
        signedAngle(b.rightAscensionDegrees - a.rightAscensionDegrees) *
        rad /
        2;
    final h =
        math.sin(d) * math.sin(d) +
        math.cos(a.declinationDegrees * rad) *
            math.cos(b.declinationDegrees * rad) *
            math.sin(r) *
            math.sin(r);
    return 2 * math.asin(math.sqrt(h.clamp(0.0, 1.0))) / rad;
  }

  static int _root(double Function(int) f, int left, int right) {
    var a = f(left);
    while (right - left > _refinementMs) {
      final mid = (left + right) ~/ 2;
      final value = f(mid);
      if (value == 0) return mid;
      if (value * a > 0) {
        left = mid;
        a = value;
      } else {
        right = mid;
      }
    }
    return (left + right) ~/ 2;
  }

  static int _minimum(double Function(int) f, int left, int right) {
    // Bounded ternary refinement after a three-point minimum bracket.
    while (right - left > _refinementMs) {
      final third = (right - left) ~/ 3;
      final a = left + third;
      final b = right - third;
      if (f(a) <= f(b)) {
        right = b;
      } else {
        left = a;
      }
    }
    return (left + right) ~/ 2;
  }
}
