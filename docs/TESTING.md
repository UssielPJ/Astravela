# Testing

## Current pyramid

- Pure Dart tests assert deterministic fixture provenance, timezone and unavailable-event behavior.
- Widget tests cover home DEMO disclosure, five tabs, synchronized hour selection, repository-backed detail, preliminary destination and red/reduced-motion settings.
- `flutter analyze`, format checking and debug APK build are CI gates.

## Commands

```powershell
cd apps/mobile
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

Goldens are deferred until bundled fonts and stable target dimensions are approved. Before live data, add contract tests with frozen provider payloads, timezone/DST tests, astronomy reference tolerances and emulator security-rule tests. Before sensor work, test wrap-around, axis remapping, calibration/accuracy and unavailable hardware.

Manual visual QA matrix: 360×800, 390×844 and tablet widths; 1.0/1.3/2.0 text scale; red/default; reduced motion on/off; TalkBack semantics; loading/error/empty/offline; portrait and supported rotations.

