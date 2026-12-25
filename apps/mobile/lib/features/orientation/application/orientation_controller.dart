import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../location/domain/observer_location.dart';
import '../data/native_orientation_source.dart';
import '../domain/orientation_models.dart';

class OrientationState {
  const OrientationState({
    this.active = false,
    this.loading = false,
    this.capabilities,
    this.orientation,
    this.message,
  });

  final bool active;
  final bool loading;
  final OrientationCapabilities? capabilities;
  final PhysicalOrientation? orientation;
  final String? message;

  OrientationState copyWith({
    bool? active,
    bool? loading,
    OrientationCapabilities? capabilities,
    PhysicalOrientation? orientation,
    String? message,
    bool clearOrientation = false,
  }) => OrientationState(
    active: active ?? this.active,
    loading: loading ?? this.loading,
    capabilities: capabilities ?? this.capabilities,
    orientation: clearOrientation ? null : orientation ?? this.orientation,
    message: message,
  );
}

final physicalOrientationSourceProvider = Provider<PhysicalOrientationSource>(
  (ref) => const NativeOrientationSource(),
);

final orientationControllerProvider =
    NotifierProvider<OrientationController, OrientationState>(
      OrientationController.new,
    );

class OrientationController extends Notifier<OrientationState> {
  StreamSubscription<RawOrientationReading>? _subscription;
  RawOrientationReading? _filtered;
  String? _owner;

  @override
  OrientationState build() {
    ref.onDispose(() => _subscription?.cancel());
    return const OrientationState();
  }

  Future<void> start(String owner, ObserverLocation location) async {
    _owner = owner;
    await _subscription?.cancel();
    _subscription = null;
    _filtered = null;
    state = const OrientationState(active: true, loading: true);
    final source = ref.read(physicalOrientationSourceProvider);
    try {
      final capabilities = await source.capabilities();
      if (_owner != owner) return;
      if (!capabilities.hasAbsoluteOrientation) {
        state = OrientationState(
          active: true,
          capabilities: capabilities,
          message: 'Este dispositivo no ofrece orientación absoluta.',
        );
        return;
      }
      double? declination;
      try {
        declination = await source.declinationDegrees(
          latitudeDegrees: location.latitudeDegrees,
          longitudeDegrees: location.longitudeDegrees,
          altitudeMeters: location.elevationMeters ?? 0,
          atUtc: DateTime.now().toUtc(),
        );
      } on Exception {
        declination = null;
      }
      if (_owner != owner) return;
      state = OrientationState(active: true, capabilities: capabilities);
      _subscription = source.readings.listen(
        (reading) {
          final smooth = _filtered == null
              ? reading
              : OrientationMath.slerpDirection(_filtered!, reading, .24);
          _filtered = smooth;
          state = state.copyWith(
            loading: false,
            orientation: OrientationMath.resolve(
              smooth,
              eastPositiveDeclinationDegrees: declination,
            ),
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          state = state.copyWith(
            loading: false,
            message: 'Orientación no disponible: $error',
            clearOrientation: true,
          );
        },
      );
    } on Exception catch (error) {
      if (_owner != owner) return;
      state = OrientationState(
        active: true,
        message: 'No fue posible iniciar los sensores: $error',
      );
    }
  }

  Future<void> stop(String owner) async {
    if (_owner != owner) return;
    _owner = null;
    await _subscription?.cancel();
    _subscription = null;
    _filtered = null;
    state = const OrientationState();
  }
}
