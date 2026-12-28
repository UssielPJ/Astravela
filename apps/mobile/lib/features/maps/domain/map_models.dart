import 'dart:math' as math;

import '../../location/domain/observer_location.dart';

class MapPoint {
  const MapPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  double distanceKilometersTo(MapPoint other) {
    const radius = 6371.0088;
    final lat1 = latitude * math.pi / 180;
    final lat2 = other.latitude * math.pi / 180;
    final dLat = lat2 - lat1;
    final dLon = (other.longitude - longitude) * math.pi / 180;
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
    return radius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}

class WebMercatorPoint {
  const WebMercatorPoint(this.xNormalized, this.yNormalized);

  final double xNormalized;
  final double yNormalized;
}

abstract final class WebMercator {
  static const maxLatitude = 85.0511287798066;

  static WebMercatorPoint project(MapPoint point) {
    final latitude = point.latitude.clamp(-maxLatitude, maxLatitude);
    final radians = latitude * math.pi / 180;
    return WebMercatorPoint(
      (point.longitude + 180) / 360,
      (1 - _asinh(math.tan(radians)) / math.pi) / 2,
    );
  }

  static MapPoint unproject(WebMercatorPoint point) {
    final longitude = point.xNormalized * 360 - 180;
    final latitude =
        math.atan(_sinh(math.pi * (1 - 2 * point.yNormalized))) * 180 / math.pi;
    return MapPoint(latitude, longitude);
  }

  static double _asinh(double value) =>
      math.log(value + math.sqrt(value * value + 1));

  static double _sinh(double value) => (math.exp(value) - math.exp(-value)) / 2;
}

class LightCell {
  const LightCell({
    required this.west,
    required this.south,
    required this.sizeDegrees,
    required this.meanRadiance,
    required this.litShare,
    required this.valuedCells,
  });

  final double west;
  final double south;
  final double sizeDegrees;
  final double meanRadiance;
  final double litShare;
  final int valuedCells;

  bool contains(MapPoint point) =>
      point.longitude >= west &&
      point.longitude < west + sizeDegrees &&
      point.latitude >= south &&
      point.latitude < south + sizeDegrees;

  MapPoint get center =>
      MapPoint(south + sizeDegrees / 2, west + sizeDegrees / 2);
}

enum LightLevel { veryLow, low, moderate, high, veryHigh }

LightLevel classifyRadiance(double value) => switch (value) {
  < 0.15 => LightLevel.veryLow,
  < 0.5 => LightLevel.low,
  < 2 => LightLevel.moderate,
  < 8 => LightLevel.high,
  _ => LightLevel.veryHigh,
};

class LightGrid {
  const LightGrid({
    required this.year,
    required this.unit,
    required this.sourceResolutionArcSeconds,
    required this.analysisCellDegrees,
    required this.notice,
    required this.cells,
  });

  final int year;
  final String unit;
  final int sourceResolutionArcSeconds;
  final double analysisCellDegrees;
  final String notice;
  final List<LightCell> cells;

  LightCell? cellAt(MapPoint point) {
    for (final cell in cells) {
      if (cell.contains(point)) return cell;
    }
    return null;
  }
}

class CountryShape {
  const CountryShape({required this.name, required this.rings});

  final String name;
  final List<List<MapPoint>> rings;
}

class MapDataset {
  const MapDataset({required this.lightGrid, required this.countries});

  final LightGrid lightGrid;
  final List<CountryShape> countries;
}

class SavedObservationPlace {
  const SavedObservationPlace({
    required this.id,
    required this.name,
    required this.point,
    required this.createdAtUtc,
    this.note,
    this.elevationMeters,
    this.ianaTimeZone,
  });

  final String id;
  final String name;
  final MapPoint point;
  final DateTime createdAtUtc;
  final String? note;
  final double? elevationMeters;
  final String? ianaTimeZone;

  ObserverLocation toObserverLocation() => ObserverLocation(
    id: 'saved-$id',
    label: name,
    latitudeDegrees: point.latitude,
    longitudeDegrees: point.longitude,
    elevationMeters: elevationMeters,
    ianaTimeZone: ianaTimeZone ?? 'Etc/UTC',
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'latitude': point.latitude,
    'longitude': point.longitude,
    'created_at': createdAtUtc.toIso8601String(),
    'note': note,
    'elevation_m': elevationMeters,
    'timezone': ianaTimeZone,
  };

  factory SavedObservationPlace.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    final createdAt = json['created_at'];
    if (id is! String ||
        name is! String ||
        latitude is! num ||
        longitude is! num ||
        createdAt is! String) {
      throw const FormatException('Lugar guardado inválido.');
    }
    return SavedObservationPlace(
      id: id,
      name: name,
      point: MapPoint(latitude.toDouble(), longitude.toDouble()),
      createdAtUtc: DateTime.parse(createdAt).toUtc(),
      note: json['note'] as String?,
      elevationMeters: (json['elevation_m'] as num?)?.toDouble(),
      ianaTimeZone: json['timezone'] as String?,
    );
  }
}
