# Project status

Last updated: 2026-12-27 (America/Mexico_City)

## Current implemented capabilities

- Flutter 3.47.6 Android app with five tabs, cached Open-Meteo forecast, validated offline astronomy/events, 518-star planetarium, one-shot foreground location, physical sky tracking and compass.
- Offline local reminders are functional for precise, validated lunar-phase and season events. The event sheet supports 24 h, 12 h, 3 h, 1 h, 30 min and 15 min advances, modification and cancellation.
- Android notification permission is requested only after an explicit supported reminder or labelled test action. Opening the app or alert centre does not request it. No exact-alarm or background-location permission is declared.
- Reminder IDs are deterministic across retries/revisions. Reconciliation uses a 180-day horizon, at most 64 pending platform alarms and four per UTC day; expired reminders never create late catch-up notifications.
- UTC instants, captured IANA presentation zone, quiet hours, category preferences, local schedule/history/read state and typed deep links persist locally. Unsupported/DEMO event classes remain visibly unavailable instead of generating invented alerts.
- The alert centre has pending, history and preference views, a real unread badge, explicit local test, permission status, remote-disabled state and links back to events. Notification taps route through a strict allowlist.
- Firebase Core/Messaging adapters compile but are not initialized and request no token at startup. Remote opt-in remains disabled without an authorized configuration.
- The optional backend contains a dependency-injected, idempotent notification job processor, leases and mock sender. Only the existing health function is exported; no scheduler, sender, project or production deployment exists.
- Firestore rules separate public read-only datasets, authenticated owner preferences/subscriptions/device registrations and server-only jobs. Device registration schema forbids precise coordinates.

## Reproducible evidence

- Baseline `HEAD` and `origin/main` matched `899cac0a91d4e631c4f68ed4b1997893973be985`; the pre-change suite passed 59 tests.
- `dart format --output=none --set-exit-if-changed lib test tool` passed with 73 files unchanged; `flutter analyze` found no issue; the complete suite passed 75 tests.
- Notification tests cover stable IDs, advances, IANA quiet hours, precision/DEMO rejection, expiry, deep-link/payload validation, persistence/read state, permission-denied drafts, deduplication, cancellation, offline recovery and horizon/day/pending caps.
- Backend lint/build passed and 5 Node tests passed for identity, subscription/precision gates, lease/idempotency, expiry/revocation and accepted-not-delivered semantics.
- Firestore Emulator tests passed 4 authorization cases: public read, public-write denial, owner isolation and server-only jobs. JDK 25 was selected explicitly; nothing was deployed.
- Final `flutter build apk --debug` passed in 79.9 seconds. APK: `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`, 215,692,459 bytes, SHA-256 `46554839EECEDA4FCA1E40A66DD24258299BB1FB93299462797DBCDDF7A2E6DD`.
- The final APK was installed on the 1080×2400 `Medium_Phone` AVD. Fresh launch and opening `/alertas` produced no permission prompt. The explicit test opened Android's permission chooser, posted a clearly non-astronomical system notification and tapping it from the background returned to the alert centre.
- A real lunar reminder produced an `RTC_WAKEUP` AlarmManager entry using the plugin receiver and an inexact one-hour window. Persistence worked with Wi-Fi/mobile data disabled. The final centre excluded test records from pending items and displayed localized state. Process logcat had no fatal, Flutter, overflow or disposed-controller marker.
- Evidence under `apps/mobile/artifacts/screenshots/`: `phase7-home.png`, `phase7-center.png`, `phase7-permission.png`, `phase7-test-sent.png`, `phase7-system-notification.png`, `phase7-opened.png`, `phase7-reminder-sheet.png`, `phase7-scheduled.png`, `phase7-preferences.png`, `phase7-offline.png` and `phase7-final-center.png`.
- Secret-pattern scan found no key/private-key marker. `git ls-files` found no APK/AAB, keystore, `.env`, `google-services.json`, service account or Apple Firebase configuration tracked.

## Scientific, delivery and privacy boundaries

- Only locally calculated, reference-validated lunar phases and seasons generate real reminders. Meteor maxima are reference calendar entries, and eclipses/conjunctions/planets/comets/asteroids/satellites/ISS/aurora/solar/favorable-condition alerts remain unavailable.
- Android accepting an alarm or FCM accepting a message is not evidence that a human received it. Schedule, app-observed test/display and read states remain separate.
- Inexact alarms can be delayed by Doze, battery saver or OEM restrictions. The app deliberately requests no exact-alarm permission and makes no timing guarantee.
- Local records contain timezone/event context but no raw coordinates. There is no account, telemetry, background location, automatic Firebase initialization or token acquisition.
- Remote FCM delivery is prepared and mock-tested only. It requires an authorized Firebase project/configuration, authentication, App Check, Secret Manager, token lifecycle/deletion, billing/budget review, scheduled-function approval and real-device send/open evidence.

## Known limitations

- No physical phone was connected. Emulator evidence cannot validate real OEM delivery delay, Doze/reboot behavior, battery cost, permission UX variants or actual user receipt.
- Reboot receivers are declared but reboot restoration was not exercised on physical hardware. Android/vendor task killing can delay inexact reminders.
- There is no production remote sender, scheduled ingestion, device registration, account/sync, provider-driven event revision or notification analytics.
- Product name, Android namespace and code license remain provisional. Provider terms and cloud pricing must be rechecked before commercial release.
- Tablet, 2× text, full TalkBack, two-OEM notification testing and low-end physical-device profiling remain release gates.

## Delivery state

- Remote: `https://github.com/UssielPJ/Astravela.git`.
- Phase 6 remains published as `c873cb25b347f0f55a4e20a1c2b843f0b39698c0`. Phase 7 implementation, validation and evidence were published as `161389b9c884a2f8c92fa7bd39eed98c112e7a60`; local `HEAD` and `origin/main` matched after that push. This final status note is delivered in the immediately following documentation commit.
