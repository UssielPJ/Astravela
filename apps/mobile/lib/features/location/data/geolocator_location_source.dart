import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../domain/automatic_location.dart';

class GeolocatorLocationSource implements AutomaticLocationSource {
  const GeolocatorLocationSource();

  @override
  Future<AutomaticLocationResult> acquire() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const AutomaticLocationResult(
        AutomaticLocationStatus.serviceDisabled,
        message: 'Activa la ubicación del sistema para obtener una lectura.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return const AutomaticLocationResult(
        AutomaticLocationStatus.permissionDeniedForever,
        message: 'El permiso está bloqueado. Puedes habilitarlo en Ajustes.',
      );
    }
    if (permission == LocationPermission.denied) {
      return const AutomaticLocationResult(
        AutomaticLocationStatus.permissionDenied,
        message: 'Sin permiso no se leyó la ubicación. La búsqueda manual sigue disponible.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 12),
        ),
      );
      final accuracy = await Geolocator.getLocationAccuracy();
      if (DateTime.now().toUtc().difference(position.timestamp.toUtc()).abs() >
          const Duration(minutes: 2)) {
        return const AutomaticLocationResult(
          AutomaticLocationStatus.stale,
          message: 'La lectura disponible tiene más de dos minutos. Intenta de nuevo.',
        );
      }
      return AutomaticLocationResult(
        AutomaticLocationStatus.available,
        fix: AutomaticLocationFix(
          latitudeDegrees: position.latitude,
          longitudeDegrees: position.longitude,
          elevationMeters: position.altitude.isFinite
              ? position.altitude
              : null,
          horizontalAccuracyMeters: position.accuracy.isFinite
              ? position.accuracy
              : null,
          verticalAccuracyMeters: position.altitudeAccuracy.isFinite
              ? position.altitudeAccuracy
              : null,
          timestampUtc: position.timestamp.toUtc(),
          precision: switch (accuracy) {
            LocationAccuracyStatus.reduced => LocationPrecision.approximate,
            LocationAccuracyStatus.precise => LocationPrecision.precise,
            _ => LocationPrecision.unknown,
          },
        ),
      );
    } on TimeoutException {
      return const AutomaticLocationResult(
        AutomaticLocationStatus.timedOut,
        message: 'La lectura tardó demasiado. Intenta de nuevo al aire libre.',
      );
    } on LocationServiceDisabledException {
      return const AutomaticLocationResult(
        AutomaticLocationStatus.serviceDisabled,
      );
    } on PermissionDeniedException {
      return const AutomaticLocationResult(
        AutomaticLocationStatus.permissionDenied,
      );
    } on Exception catch (error) {
      return AutomaticLocationResult(
        AutomaticLocationStatus.unavailable,
        message: 'No se pudo obtener una lectura: $error',
      );
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
