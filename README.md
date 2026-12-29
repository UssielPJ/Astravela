# Astravela

Astravela is a provisional Android-first pocket astronomical observatory. It combines explicit manual locality selection, cached Open-Meteo forecast data, validated offline Sun/Moon/planet calculations, a local-first event calendar and an offline bright-star planetarium. Editorial recommendations and AstroScore remain clearly labelled **DEMO**; unsupported data is not fabricated.

The V2.2 instrument interface uses five primary destinations: **Inicio, Mapa, Luz, NASA and Agenda**. Mapa renders a reproducible 518-star BSC5P subset plus Sun, Moon and Mercury through Neptune; Luz exposes the offline Natural Earth/EOG radiance explorer without converting radiance into Bortle or SQM. NASA loads APOD, CelesTrak ISS elements and NASA/JPL NEO approaches on explicit request, with local caches and independent failure states. ISS positions and passes are propagated estimates; NEO proximity does not imply impact risk.

Manual sky controls, opt-in physical tracking, scientific layers, search, object details, typed deep links and an accessible object list remain available. A functional compass and one-shot foreground location are explicit user actions; catalog and astronomy calculations remain offline. Local fonts and red-mode tokens are bundled, so the visual system makes no runtime font request.

## Run

Verified founding environment: Flutter 3.47.6, Dart 3.13.5, Android SDK 36/build-tools 36.0.0 and Android Studio JDK 25.

```powershell
cd apps/mobile
flutter pub get
flutter run
```

Quality checks:

```powershell
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

The app starts without an account, Firebase configuration, permission prompt or provider traffic. Only explicit locality search/forecast uses Open-Meteo; GPS is requested only after **Usar mi ubicación**. Local reminders for validated lunar phases and seasons work offline and request notification permission only after an explicit action. Remote FCM delivery is prepared but disabled and unconfigured. See `docs/PROJECT_STATUS.md` for evidence, sources and limitations.

## Repository guide

- `apps/mobile`: Flutter app, catalog importer/assets and tests.
- `backend/functions`: optional health function plus an undeployed, mock-tested notification job pipeline.
- `firebase`: restrictive public/owner/server Firestore boundaries and emulator tests; no production deployment.
- `docs`: product, architecture, data, science, privacy, testing and delivery.
- `.agent`: living execution plans.

Start with `AGENTS.md`, then `docs/PROJECT_STATUS.md`. Product name, Android namespace and code license remain provisional; third-party data retain their own terms.
