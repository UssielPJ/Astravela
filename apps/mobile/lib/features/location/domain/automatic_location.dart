enum AutomaticLocationStatus {
  available,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timedOut,
  stale,
  unavailable,
}

enum LocationPrecision { approximate, precise, unknown }

class AutomaticLocationFix {
  const AutomaticLocationFix({
    required this.latitudeDegrees,
    required this.longitudeDegrees,
    required this.timestampUtc,
    required this.precision,
    this.elevationMeters,
    this.horizontalAccuracyMeters,
    this.verticalAccuracyMeters,
  });

  final double latitudeDegrees;
  final double longitudeDegrees;
  final double? elevationMeters;
  final double? horizontalAccuracyMeters;
  final double? verticalAccuracyMeters;
  final DateTime timestampUtc;
  final LocationPrecision precision;

  Duration ageAt(DateTime now) => now.toUtc().difference(timestampUtc.toUtc());
}

class AutomaticLocationResult {
  const AutomaticLocationResult(this.status, {this.fix, this.message});

  final AutomaticLocationStatus status;
  final AutomaticLocationFix? fix;
  final String? message;

  bool get isSuccess =>
      status == AutomaticLocationStatus.available && fix != null;
}

abstract interface class AutomaticLocationSource {
  Future<AutomaticLocationResult> acquire();
  Future<void> openLocationSettings();
  Future<void> openAppSettings();
}
