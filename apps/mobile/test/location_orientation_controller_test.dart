import 'dart:async';

import 'package:astravela/features/home/application/home_controller.dart';
import 'package:astravela/features/location/domain/automatic_location.dart';
import 'package:astravela/features/location/domain/observer_location.dart';
import 'package:astravela/features/location/presentation/location_search_sheet.dart';
import 'package:astravela/features/orientation/application/orientation_controller.dart';
import 'package:astravela/features/orientation/domain/orientation_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('location permission is requested only after explicit action', (
    tester,
  ) async {
    final source = _DeniedLocationSource();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [automaticLocationSourceProvider.overrideWithValue(source)],
        child: const MaterialApp(home: Scaffold(body: LocationSearchSheet())),
      ),
    );
    expect(source.acquireCalls, 0);
    expect(find.text('Usar mi ubicación'), findsOneWidget);
    await tester.tap(find.byKey(const Key('use-device-location')));
    await tester.pump();
    expect(source.acquireCalls, 1);
    expect(
      find.textContaining('La búsqueda manual sigue disponible'),
      findsOneWidget,
    );
  });

  test(
    'orientation controller resolves declination and cancels its stream',
    () async {
      final source = _StreamOrientationSource();
      final container = ProviderContainer(
        overrides: [
          physicalOrientationSourceProvider.overrideWithValue(source),
        ],
      );
      addTearDown(container.dispose);
      const location = ObserverLocation(
        id: 'fixture',
        label: 'Fixture',
        latitudeDegrees: 25,
        longitudeDegrees: -100,
        elevationMeters: 500,
        ianaTimeZone: 'America/Monterrey',
      );
      await container
          .read(orientationControllerProvider.notifier)
          .start('test', location);
      source.add(
        RawOrientationReading(
          east: 0,
          magneticNorth: 1,
          up: 0,
          timestampUtc: DateTime.now().toUtc(),
          sensorAccuracy: 3,
          source: 'fake',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final reading = container.read(orientationControllerProvider).orientation;
      expect(reading, isNotNull);
      expect(reading!.azimuthDegrees, closeTo(7, 1e-9));
      expect(reading.reference, OrientationNorthReference.trueNorth);

      await container.read(orientationControllerProvider.notifier).stop('test');
      expect(source.cancelled, isTrue);
      expect(container.read(orientationControllerProvider).active, isFalse);
    },
  );
}

class _DeniedLocationSource implements AutomaticLocationSource {
  int acquireCalls = 0;

  @override
  Future<AutomaticLocationResult> acquire() async {
    acquireCalls++;
    return const AutomaticLocationResult(
      AutomaticLocationStatus.permissionDenied,
      message: 'Sin permiso. La búsqueda manual sigue disponible.',
    );
  }

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<void> openLocationSettings() async {}
}

class _StreamOrientationSource implements PhysicalOrientationSource {
  bool cancelled = false;
  late final _controller = StreamController<RawOrientationReading>(
    onCancel: () => cancelled = true,
  );

  void add(RawOrientationReading value) => _controller.add(value);

  @override
  Stream<RawOrientationReading> get readings => _controller.stream;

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
  }) async => 7;
}
