# ADR 0009: foreground location and native physical orientation

Status: accepted for Phase 6 on 2026-12-24.

## Context

Astravela needs an observer position and absolute physical pointing direction while preserving manual/offline operation. GPS does not supply a locality name or IANA timezone. Android orientation sensors can be relative, magnetic or system-fused, and astronomical azimuth is true-north referenced.

## Decision

Use `geolocator 14.2.0` only for an explicitly initiated, one-shot foreground fix and Android permission/service state. Declare coarse and fine permissions, not background location. Require confirmation of a valid bundled IANA identifier before persisting a GPS-derived observer.

Use a narrow Kotlin EventChannel around `SensorManager`, preferring `TYPE_ROTATION_VECTOR` and falling back to `TYPE_GEOMAGNETIC_ROTATION_VECTOR`. Expose separate capability flags and Android accuracy. Define observation as rear-camera device `−Z`, transformed by Android's rotation matrix into east/magnetic-north/up. Use `GeomagneticField` for dated, altitude-aware east-positive declination and apply it once in Dart. A Riverpod controller owns filtering and lifecycle; a simulated source owns deterministic tests.

Manual locality and manual Cielo gestures are permanent fallbacks. Physical tracking is opt-in and stops on background, route disposal or toggle-off. Solar and near-solar target guidance is suppressed.

## Consequences

- No account, telemetry, continuous GPS, background permission or movement history is added.
- Android controls the fused-sensor implementation and geomagnetic model; hardware capability and model age vary by device.
- Approximate location is useful but cannot be represented as precise. Timezone confirmation adds one user step and avoids a false phone-timezone assumption.
- Emulator testing covers state and synthetic vectors, not real magnetic accuracy, latency or power. Physical acceptance follows the protocol in `TESTING.md`.
