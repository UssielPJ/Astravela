import 'package:flutter/services.dart';

import '../domain/orientation_models.dart';

class NativeOrientationSource implements PhysicalOrientationSource {
  const NativeOrientationSource({
    this._methods = const MethodChannel('astravela/orientation_methods'),
    this._events = const EventChannel('astravela/orientation_events'),
  });

  final MethodChannel _methods;
  final EventChannel _events;

  @override
  Stream<RawOrientationReading> get readings => _events
      .receiveBroadcastStream()
      .where((event) => event is Map)
      .map((event) => _parse(Map<Object?, Object?>.from(event as Map)));

  RawOrientationReading _parse(Map<Object?, Object?> value) =>
      RawOrientationReading(
        east: (value['east'] as num).toDouble(),
        magneticNorth: (value['north'] as num).toDouble(),
        up: (value['up'] as num).toDouble(),
        timestampUtc: DateTime.fromMillisecondsSinceEpoch(
          (value['timestampMillis'] as num).round(),
          isUtc: true,
        ),
        sensorAccuracy: (value['accuracy'] as num?)?.round() ?? -1,
        source: value['source'] as String? ?? 'android-sensor',
        screenUpEast: (value['screenUpEast'] as num?)?.toDouble(),
        screenUpMagneticNorth: (value['screenUpNorth'] as num?)?.toDouble(),
        screenUpWorldUp: (value['screenUpUp'] as num?)?.toDouble(),
      );

  @override
  Future<OrientationCapabilities> capabilities() async {
    final value = await _methods.invokeMapMethod<String, Object?>(
      'getCapabilities',
    );
    bool flag(String key) => value?[key] == true;
    return OrientationCapabilities(
      rotationVector: flag('rotationVector'),
      geomagneticRotationVector: flag('geomagneticRotationVector'),
      gyroscope: flag('gyroscope'),
      accelerometer: flag('accelerometer'),
      magnetometer: flag('magnetometer'),
      gravity: flag('gravity'),
    );
  }

  @override
  Future<double?> declinationDegrees({
    required double latitudeDegrees,
    required double longitudeDegrees,
    required double altitudeMeters,
    required DateTime atUtc,
  }) => _methods.invokeMethod<double>('geomagneticDeclination', {
    'latitude': latitudeDegrees,
    'longitude': longitudeDegrees,
    'altitude': altitudeMeters,
    'timestampMillis': atUtc.millisecondsSinceEpoch,
  });
}

class SimulatedOrientationSource implements PhysicalOrientationSource {
  SimulatedOrientationSource(this.readings);

  @override
  final Stream<RawOrientationReading> readings;

  @override
  Future<OrientationCapabilities> capabilities() async =>
      const OrientationCapabilities(
        rotationVector: true,
        geomagneticRotationVector: false,
        gyroscope: true,
        accelerometer: true,
        magnetometer: true,
        gravity: true,
      );

  @override
  Future<double?> declinationDegrees({
    required double latitudeDegrees,
    required double longitudeDegrees,
    required double altitudeMeters,
    required DateTime atUtc,
  }) async => 0;
}
