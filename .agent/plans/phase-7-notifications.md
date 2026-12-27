# Phase 7 — local notifications and remote-ready delivery

## Outcome and acceptance criteria

Deliver an offline-first notification subsystem with deterministic event reminders, explicit Android permission UX, local persistence/history, a functional notification centre, validated deep links, and opt-in remote-provider contracts. Prepare but do not deploy Firebase/FCM and server job processing. Preserve all prior capabilities and start without Firebase, an account, Internet, or an automatic permission request.

Acceptance requires format/analyze/tests/APK, TypeScript build/tests, emulator evidence for explicit permission and a clearly labelled test notification, secret/artifact review, current documentation, a coherent commit, push, and exact `HEAD`/`origin/main` equality. Real FCM delivery must remain unclaimed without an authorized project.

## Observed baseline

- Initial clean `HEAD` and `origin/main`: `899cac0a91d4e631c4f68ed4b1997893973be985`.
- Baseline `flutter test`: **59 passed**.
- Existing `AlertPreference` and `NotificationJob` are minimal dormant contracts in the home domain; no scheduler, permission flow, persistence, history, or delivery evidence exists.
- `/alertas` is a preview and event detail exposes a disabled future CTA.
- Firebase mobile configuration is absent. Functions contain only a health endpoint; Firestore and Storage deny every request.

## Decisions and rationale

- Use a feature-first notifications module with pure domain contracts and injected clock/local/remote providers. Rules do not depend on Flutter, Firebase, or widgets.
- Use `flutter_local_notifications` for Android local display/scheduling and its pending-request API. Schedule inexact alarms to respect battery/Play policy; do not declare exact-alarm permissions.
- Request `POST_NOTIFICATIONS` only when a user enables the first supported alert or explicitly runs a labelled test.
- Persist UTC instants and IANA presentation zones. Quiet hours use the selected observer's IANA zone captured by each reminder.
- Use stable deterministic IDs derived from event ID, source revision, advance, zone, and fixed schema version. Scheduling is not delivery; history records only app-observed actions and explicitly labelled test/display events.
- Enable only precise validated lunar-phase and season events. Meteor reference maxima and unsupported categories do not produce local-visibility alerts.
- Cap pending reminders and use a documented rolling horizon. Reconcile on explicit changes and app opening; never flood expired reminders.
- Keep remote messaging disabled by default. Provide payload validation, registration/revocation contracts and a simulated provider. Firebase packages/integration may be compiled only if the app remains functional without configuration; no token is requested at startup.
- Backend services use injected sender/store interfaces, idempotency keys and leases. Firebase Admin is the future trusted sender; mocks prove behavior without claiming device delivery.
- Keep Firestore deny-by-default unless emulator-tested owner/server separation can be expressed without weakening anonymous access.

## Milestones

- [x] Read required repository/science/design/security instructions and verify baseline synchronization/tests.
- [x] Implement notification domain, persistence, rules, reconciliation and local Android adapter.
- [x] Implement permission-aware centre, event reminder editing, badge and deep-link handling.
- [x] Add optional remote contracts/payload validation and no-config startup path.
- [x] Add backend idempotent job pipeline, restrictive data design and tests.
- [x] Add deterministic Flutter/backend/rules tests and update documentation.
- [x] Validate APK on emulator, capture evidence, audit secrets/artifacts, commit and push.

## Risks and mitigations

- Android/OEM battery restrictions can delay inexact alarms: disclose this and reconcile pending requests rather than promising exact delivery.
- Package/SDK requirements can force broad Android upgrades: select the narrowest maintained compatible version and verify a debug build before UI work.
- Android cannot prove notification delivery from scheduling alone: keep scheduled, displayed-by-app and read states separate.
- Remote payloads can inject arbitrary routes: accept only typed routes and bounded known identifiers/timestamps.
- Event revisions or timezone changes can duplicate jobs: deterministic keys plus cancel/reschedule reconciliation.
- Firebase configuration may be absent: remote provider remains disabled/simulated and startup performs no Firebase initialization.

## Validation commands and actual results

Run Flutter commands from `apps/mobile`, backend commands from `backend/functions`, and Firebase emulator commands from repository root. Record actual results as work progresses.

- Baseline `flutter test`: **59 passed**.
- Source format: 73 files unchanged; static analysis: no issues; Flutter: 75 tests passed.
- Debug APK: passed in 79.9 seconds; 215,692,459 bytes; SHA-256 `46554839EECEDA4FCA1E40A66DD24258299BB1FB93299462797DBCDDF7A2E6DD`.
- Backend lint/build: passed; Node notification tests: 5 passed.
- Firestore rules emulator: 4 tests passed with JDK 25; no deployment.
- Emulator flows: no startup prompt, explicit permission, test system notification/open, real inexact alarm, preference/history UI and offline persistence passed; process logcat clean.
- Secret/generated-artifact audit: no tracked APK/config/key/private environment file and no secret marker found.
- Functional publication: `161389b9c884a2f8c92fa7bd39eed98c112e7a60`; local `HEAD` and `origin/main` matched after push. Final status note follows as a documentation-only commit.

## Unresolved questions

- No authorized Firebase project/configuration is present, so real FCM registration/send/open evidence is unavailable by design.
- Physical-device OEM delivery behavior and reboot handling require later hardware validation.
- Product name, Android namespace, code license and production provider/commercial policies remain provisional.

## Next safe actions

Resolve compatible package versions and Android manifest requirements, then implement the pure domain/storage/reconciliation slice with deterministic tests before connecting platform APIs or UI.
