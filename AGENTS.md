# AGENTS.md

## Purpose and sources of truth

Astravela is an Android-first pocket astronomical observatory. The product name and Android identifier remain provisional. Read `IDENTIDAD_VISUAL.md` and `docs/DESIGN_SYSTEM.md` before every visual change. Read `docs/ASTRONOMY.md` before scientific calculations, `docs/SECURITY_PRIVACY.md` before data or permission work, and `.agent/PLANS.md` for complex tasks. Continuity lives in `docs/PROJECT_STATUS.md`.

## Repository map

- `apps/mobile`: Flutter application and tests.
- `backend/functions`: optional TypeScript Cloud Functions scaffold; not required by demo mode.
- `firebase`: local emulator rules and indexes; never deploy implicitly.
- `docs`: product, architecture, science, design, security, testing and delivery decisions.
- `.agent/plans`: living execution plans.

## Commands

Run Flutter commands from `apps/mobile`:

```powershell
flutter pub get
dart format .
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
flutter run
```

Run Firebase locally from the repository root with `firebase emulators:start --project astravela-demo`; it is optional and the app demo must not contact it on startup. Use Android Studio's JDK 25 for emulators.

## Engineering rules

- Use idiomatic Dart, explicit boundary types, immutable domain models, feature-first modules and reusable widgets. Code identifiers are English; initial UI copy is Spanish and localization-ready.
- Domain entities must not depend on Flutter, Firebase, HTTP DTOs or widgets. Screens use providers/controllers and repository interfaces; never call external APIs directly.
- Preserve accessibility, semantic labels, 48 dp targets, large-text resilience, reduced motion and explicit loading/error/empty/offline states.
- Do not change palette, typography, navigation, motion or hierarchy arbitrarily. Prefer meaningful data over decoration.
- Never invent predictions or mix observed, forecast, calculated, editorial and demo data. Display unit, temporal/location context, provenance, uncertainty and staleness. Unknown is not zero. Scientific calculations require reference fixtures and tests.
- Never commit secrets, precise user locations, tokens, service accounts, signing keys or sensitive logs. Do not loosen permissions or Firebase rules to pass tests. No deployment, billing, publishing or destructive action without explicit approval.
- Git changes should be small and coherent. Never force-push or overwrite user work. Review diffs, generated artifacts and secrets before commits.

## Definition of done

The implementation works, reproducible format/analyze/tests/build evidence exists, relevant docs and `docs/PROJECT_STATUS.md` are current, limitations are explicit, and no unverified claim is recorded as complete.

