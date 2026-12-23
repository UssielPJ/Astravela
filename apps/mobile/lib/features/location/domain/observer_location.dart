class ObserverLocation {
  const ObserverLocation({
    required this.id,
    required this.label,
    required this.latitudeDegrees,
    required this.longitudeDegrees,
    required this.ianaTimeZone,
    this.elevationMeters,
    this.countryCode,
    this.adminArea,
    this.accuracyMeters,
  });

  final String id;
  final String label;
  final double latitudeDegrees;
  final double longitudeDegrees;
  final double? elevationMeters;
  final String ianaTimeZone;
  final String? countryCode;
  final String? adminArea;
  final double? accuracyMeters;

  Map<String, Object?> toJson() => {
    'id': id,
    'label': label,
    'latitude': latitudeDegrees,
    'longitude': longitudeDegrees,
    'elevation': elevationMeters,
    'timezone': ianaTimeZone,
    'country_code': countryCode,
    'admin_area': adminArea,
    'accuracy_meters': accuracyMeters,
  };

  factory ObserverLocation.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final label = json['label'];
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    final timeZone = json['timezone'];
    if (id is! String ||
        label is! String ||
        latitude is! num ||
        longitude is! num ||
        timeZone is! String ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const FormatException('Localidad guardada inválida.');
    }
    return ObserverLocation(
      id: id,
      label: label,
      latitudeDegrees: latitude.toDouble(),
      longitudeDegrees: longitude.toDouble(),
      elevationMeters: (json['elevation'] as num?)?.toDouble(),
      ianaTimeZone: timeZone,
      countryCode: json['country_code'] as String?,
      adminArea: json['admin_area'] as String?,
      accuracyMeters: (json['accuracy_meters'] as num?)?.toDouble(),
    );
  }
}

abstract interface class LocationProvider {
  Future<ObserverLocation?> currentLocation();
}

abstract interface class PreciseLocationProvider implements LocationProvider {
  Future<bool> isAvailable();
}
